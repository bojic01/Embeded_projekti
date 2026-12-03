`ifndef MAZE_SCOREBOARD_SV
`define MAZE_SCOREBOARD_SV

// Scoreboard ima dva ulaza: axi_imp za AXI transakcije i cpu_mem_imp za BRAM citanja.
`uvm_analysis_imp_decl(_axi)
`uvm_analysis_imp_decl(_cpu_mem)

// Zatim poredi svaku DUT celiju sa odgovarajucom referentnom celijom generisanom iz C++ koda
import "DPI-C" function void run_ref_model(
  input int rows,
  input int cols,
  input int seed,
  output byte ref_maze[]
);

class maze_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(maze_scoreboard)

  localparam int unsigned MIN_DIMENSION = 3;
  localparam int unsigned MAX_DIMENSION = 30;

  // Scoreboard ima dva ulaza: axi_imp za AXI transakcije...
  uvm_analysis_imp_axi #(
    maze_axi_seq_item,
    maze_scoreboard
  ) axi_imp;

  // ... i cpu_mem_imp za BRAM citanja.
  uvm_analysis_imp_cpu_mem #(
    maze_cpu_mem_seq_item,
    maze_scoreboard
  ) cpu_mem_imp;

  int unsigned current_rows;
  int unsigned current_cols;
  int unsigned expected_cells;
  int unsigned read_count;

  byte dut_maze[];
  byte ref_maze[];
  bit  read_seen[];

  bit collection_active;

  // Scoreboard takodje sakuplja coverage. Sakuplja:
  //   1. AXI READ/WRITE operacije
  //   2. Pristup registrima 0x0, 0x4, 0x8 i 0xC
  covergroup maze_axi_cg with function sample(
    axi_op_e op,
    bit [3:0] addr
  );
    option.per_instance = 1;

    // 1. AXI READ/WRITE operacije
    operation_cp: coverpoint op {
      bins read_operation  = {AXI_READ};
      bins write_operation = {AXI_WRITE};
    }

    // 2. Pristup registrima 0x0, 0x4, 0x8 i 0xC
    // 5. Nelegalne adrese (unsupported_address)
    address_cp: coverpoint addr {
      bins rows_register  = {4'h0};
      bins cols_register  = {4 me4};
      bins start_register = {4'h8};
      bins ready_register = {4'hC};

      illegal_bins unsupported_address = default;
    }
  endgroup

  // Scoreboard takodje sakuplja coverage. Sakuplja:
  //   3. Male, srednje i velike velicine kvadratne matrice
  //   5. Nelegalne dimenzije i nekvadratne matrice
  covergroup maze_dimension_cg with function sample(
    int unsigned rows,
    int unsigned cols
  );
    option.per_instance = 1;

    // 3. Male, srednje i velike velicine kvadratne matrice
    dimension_cp: coverpoint rows iff (rows == cols) {
      bins small_dimension  = {[3:10]};
      bins medium_dimension = {[11:20]};
      bins large_dimension  = {[21:30]};

      illegal_bins invalid_dimension = default;
    }

    // 5. Nekvadratne matrice
    square_matrix_cp: coverpoint (rows == cols) {
      bins square_matrix = {1'b1};
      illegal_bins non_square_matrix = {1'b0};
    }
  endgroup

  // Scoreboard takodje sakuplja coverage. Sakuplja:
  //   4. Pojavljivanje prolaza 0 i zida 1
  //   5. Nelegalne vrednosti celija
  covergroup maze_cell_cg with function sample(
    bit [7:0] cell_value
  );
    option.per_instance = 1;

    // 4. Pojavljivanje prolaza 0 i zida 1
    cell_value_cp: coverpoint cell_value {
      bins passage = {8'h00};
      bins wall    = {8'h01};

      illegal_bins invalid_cell_value = default;
    }
  endgroup

  function new(
    string name = "maze_scoreboard",
    uvm_component parent = null
  );
    super.new(name, parent);

    axi_imp     = new("axi_imp", this);
    cpu_mem_imp = new("cpu_mem_imp", this);

    maze_axi_cg       = new();
    maze_dimension_cg = new();
    maze_cell_cg      = new();

    current_rows = MIN_DIMENSION;
    current_cols = MIN_DIMENSION;
  endfunction

  function void write_axi(maze_axi_seq_item item);
    maze_axi_cg.sample(item.op, item.addr);

    if (item.op != AXI_WRITE) begin
      return;
    end

    case (item.addr)
      // Preko AXI transakcija pamti rows i cols.
      4'h0: begin
        current_rows = item.data;
      end

      4'h4: begin
        current_cols = item.data;
      end

      // Kada vidi start=1, alocira nizove velicina rows*cols (u prepare_collection).
      4'h8: begin
        if (item.data[0]) begin
          maze_dimension_cg.sample(
            current_rows,
            current_cols
          );

          prepare_collection();
        end
      end

      default: begin
      end
    endcase
  endfunction

  // Kada vidi start=1, alocira nizove velicina rows*cols.
  function void prepare_collection();
    if (current_rows < MIN_DIMENSION ||
        current_rows > MAX_DIMENSION ||
        current_cols < MIN_DIMENSION ||
        current_cols > MAX_DIMENSION ||
        current_rows != current_cols) begin

      `uvm_error(
        "SCB_CONFIG",
        $sformatf(
          "Nevalidne dimenzije: rows=%0d cols=%0d",
          current_rows,
          current_cols
        )
      )

      collection_active = 1'b0;
      return;
    end

    expected_cells = current_rows * current_cols;
    read_count     = 0;

    dut_maze = new[expected_cells];
    ref_maze = new[expected_cells];
    read_seen = new[expected_cells];

    collection_active = 1'b1;
  endfunction

  // Preko CPU transakcija:
  function void write_cpu_mem(maze_cpu_mem_seq_item item);
    int unsigned cell_index;

    if (!collection_active || item.we) begin
      return;
    end

    // Preko CPU transakcija: 1. Proverava da je adresa deljiva sa 4
    if ((item.addr % 4) != 0) begin
      `uvm_error(
        "SCB_ADDRESS",
        $sformatf(
          "Neporavnata BRAM adresa: 0x%0h",
          item.addr
        )
      )

      return;
    end

    // Preko CPU transakcija: 2. Pretvara fizicku adresu u indeks: cell_index = item.addr/4
    cell_index = item.addr / 4;

    if (cell_index >= expected_cells) begin
      `uvm_error(
        "SCB_ADDRESS",
        $sformatf(
          "Celija %0d je van opsega 0-%0d",
          cell_index,
          expected_cells - 1
        )
      )

      return;
    end

    // Preko CPU transakcija: 3. Cuva rdata u dut_maze[cell_index]
    dut_maze[cell_index] = item.rdata;

    maze_cell_cg.sample(item.rdata);

    // Preko CPU transakcija: 4. Belezi koje celije su vec procitane
    if (!read_seen[cell_index]) begin
      read_seen[cell_index] = 1'b1;
      read_count++;
    end

    // Preko CPU transakcija: 5. Kada prikupi sve celije, poziva referentni model(c++ kod)
    if (read_count == expected_cells) begin
      collection_active = 1'b0;
      verify_against_ref_model();
    end
  endfunction

  function void verify_against_ref_model();
    int unsigned errors;

    errors = 0;

    // Kada prikupi sve celije, poziva referentni model(c++ kod)
    run_ref_model(
      current_rows,
      current_cols,
      1,
      ref_maze
    );

    // Zatim poredi svaku DUT celiju sa odgovarajucom referentnom celijom
    for (int unsigned index = 0;
         index < expected_cells;
         index++) begin
      if (dut_maze[index] !== ref_maze[index]) begin
        `uvm_error(
          "SCB_MISMATCH",
          $sformatf(
            "Celija %0d: DUT=0x%0h REF=0x%0h",
            index,
            dut_maze[index],
            ref_maze[index]
          )
        )

        errors++;
      end
    end

    if (errors == 0) begin
      `uvm_info(
        "SCB_PASS",
        $sformatf(
          "DUT i REF se poklapaju za %0dx%0d lavirint",
          current_rows,
          current_cols
        ),
        UVM_LOW
      )
    end
    else begin
      `uvm_error(
        "SCB_FAIL",
        $sformatf(
          "Pronadjeno je %0d gresaka",
          errors
        )
      )
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info(
      "COVERAGE",
      $sformatf(
        "AXI=%0.2f%% DIMENSION=%0.2f%% CELL=%0.2f%%",
        maze_axi_cg.get_inst_coverage(),
        maze_dimension_cg.get_inst_coverage(),
        maze_cell_cg.get_inst_coverage()
      ),
      UVM_LOW
    )
  endfunction

endclass

`endif