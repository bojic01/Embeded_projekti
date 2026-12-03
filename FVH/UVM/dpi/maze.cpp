#include <cstdint>
#include <cstdio>
#include <svdpi.h>

constexpr int MAX_ROWS = 30;
constexpr int MAX_COLS = 30;
constexpr int MAX_CELLS = MAX_ROWS * MAX_COLS;

static std::uint8_t maze[MAX_ROWS][MAX_COLS];
static std::uint8_t lfsr_state = 1u;

static void seed_lfsr(int seed)
{
    lfsr_state = static_cast<std::uint8_t>(seed) & 0x7u;

    if (lfsr_state == 0u) {
        lfsr_state = 1u;
    }
}

static int lfsr_rand()
{
    const int result = lfsr_state & 0x3u;

    const std::uint8_t feedback =
        ((lfsr_state >> 2u) ^
         (lfsr_state >> 1u)) & 0x1u;

    lfsr_state =
        static_cast<std::uint8_t>(
            ((lfsr_state & 0x3u) << 1u) |
            feedback
        );

    return result;
}

static void generate_maze(
    int rows,
    int cols,
    std::uint8_t* output)
{
    int stack_x[MAX_CELLS];
    int stack_y[MAX_CELLS];
    int stack_top = -1;

    int directions[4][2] = {
        { 0,  1},
        { 0, -1},
        { 1,  0},
        {-1,  0}
    };

    for (int row = 0; row < rows; row++) {
        for (int col = 0; col < cols; col++) {
            maze[row][col] = 1u;
        }
    }

    stack_top++;
    stack_x[stack_top] = 0;
    stack_y[stack_top] = 0;
    maze[0][0] = 0u;

    while (stack_top >= 0) {
        const int current_x = stack_x[stack_top];
        const int current_y = stack_y[stack_top];
        stack_top--;

        for (int direction = 0;
             direction < 4;
             direction++) {
            const int random_direction = lfsr_rand();

            const int temp_x = directions[direction][0];
            const int temp_y = directions[direction][1];

            directions[direction][0] =
                directions[random_direction][0];
            directions[direction][1] =
                directions[random_direction][1];

            directions[random_direction][0] = temp_x;
            directions[random_direction][1] = temp_y;
        }

        for (int direction = 0;
             direction < 4;
             direction++) {
            const int new_x =
                current_x + 2 * directions[direction][0];
            const int new_y =
                current_y + 2 * directions[direction][1];

            if (new_x >= 0 && new_x < rows &&
                new_y >= 0 && new_y < cols &&
                maze[new_x][new_y] == 1u) {
                maze[
                    new_x - directions[direction][0]
                ][
                    new_y - directions[direction][1]
                ] = 0u;

                maze[new_x][new_y] = 0u;

                stack_top++;
                stack_x[stack_top] = new_x;
                stack_y[stack_top] = new_y;
            }
        }
    }

    for (int row = 0; row < rows; row++) {
        for (int col = 0; col < cols; col++) {
            output[row * cols + col] = maze[row][col];
        }
    }
}

extern "C" void run_ref_model(
    int rows,
    int cols,
    int seed,
    const svOpenArrayHandle output_handle)
{
    if (rows <= 0 || rows > MAX_ROWS ||
        cols <= 0 || cols > MAX_COLS) {
        std::fprintf(stderr, "Nevalidne dimenzije lavirinta\n");
        return;
    }

    const int cell_count = rows * cols;

    if (svSize(output_handle, 1) < cell_count) {
        std::fprintf(stderr, "DPI izlazni niz je premali\n");
        return;
    }

    std::uint8_t generated[MAX_CELLS] = {};

    seed_lfsr(seed);
    generate_maze(rows, cols, generated);

    const int low_index = svLow(output_handle, 1);

    for (int index = 0; index < cell_count; index++) {
        void* element =
            svGetArrElemPtr1(output_handle, low_index + index);

        if (element == nullptr) {
            std::fprintf(stderr, "DPI pristup nizu nije uspeo\n");
            return;
        }

        *static_cast<signed char*>(element) =
            static_cast<signed char>(generated[index]);
    }
}
