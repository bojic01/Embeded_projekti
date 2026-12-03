# Funkcionalna verifikacija hardverskog akceleratora (UVM)

Projekat se bavi funkcionalnom verifikacijom hardverskog dizajna (DUT - Design Under Test) korišćenjem UVM (Universal Verification Methodology) metodologije. Kompletno verifikaciono okruženje, uključujući agente, sekvence i skorborad, napisano je u SystemVerilog jeziku. Cilj projekta je bio da se kroz automatizovane testove detaljno ispita i potvrdi da hardverski sistem ispravno izvršava zadatu funkcionalnost pre same sinteze i implementacije na FPGA.

## Neophodni alati

Da biste pokrenuli verifikaciju, potrebno je da imate:
*   **Xilinx Vivado** (verzija koja podržava SystemVerilog i UVM. Preporuka je 2020.2 vivado).
*   **Podešena UVM biblioteka:** Pošto Vivado po defaultu nekada nema kompajliranu UVM biblioteku, potrebno je u okviru Vivado projekta (ili preko Tcl skripte) omogućiti kompilaciju UVM paketa (npr. dodavanjem `-L uvm` ili kompajliranjem `uvm_pkg.sv`).

## Kako pokrenuti

Pošto je projekat automatizovan, pokretanje je veoma jednostavno:
1. Otvorite Xilinx Vivado.
2. U donjem delu ekrana, u okviru **Tcl Console**, pokrenite skriptu iz foldera `SCRIPTS` (npr. kucanjem `source scripts/run_sim.tcl`). 
3. Ova skripta će automatski kreirati projekat, dodati UVM biblioteku, učitati DUT i verifikacione fajlove, i pokrenuti simulaciju.
4. Rezultati simulacije (logovi i UVM izveštaji o uspešnosti testova) biće prikazani u Tcl konzoli.

## Struktura repozitorijuma

- `DOKUMENTACIJA/` — Detaljna projektna dokumentacija (verifikacioni plan i opis testova)
- `DUT/` — HDL kodovi hardverskog sistema koji se testira (Design Under Test)
- `SCRIPTS/` — Tcl skripta za automatsko pokretanje i podešavanje Vivado simulacije
- `UVM/` — SystemVerilog kodovi verifikacionog okruženja (testovi, sekvence, agenti, itd.)
