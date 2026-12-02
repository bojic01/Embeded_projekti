#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xil_io.h"
#include "xparameters.h"
#include "xil_cache.h"
#include "xtime_l.h" 

#define ADDR_ROWS   0
#define ADDR_COLS   4
#define ADDR_START  8
#define ADDR_READY  12

#define SIZE_ROWS   25
#define SIZE_COLS   25

#define IP_ADDR     XPAR_DFS_0_S00_AXI_BASEADDR
#define BRAM_ADDR   XPAR_AXI_BRAM_CTRL_0_S_AXI_BASEADDR

int main()
{
    init_platform();
    Xil_DCacheDisable();
    Xil_ICacheDisable();

    XTime tStart, tEnd;
    double execution_time;

    printf("=== DFS Lavirint Generator Start ===\n");


    //DFS IP: postavljanje parametara
    // ---------------------------------------------------
    Xil_Out8(IP_ADDR + ADDR_ROWS, SIZE_ROWS);
    Xil_Out8(IP_ADDR + ADDR_COLS, SIZE_COLS);

    printf("Pokrećem DFS IP...\n");
    printf("Čekam da IP završi (ready = 1)...\n");


    XTime_GetTime(&tStart);

    Xil_Out8(IP_ADDR + ADDR_START, 1);

    while (Xil_In8(IP_ADDR + ADDR_READY) != 1) {
        // čekanje
    }

    XTime_GetTime(&tEnd);

    Xil_Out8(IP_ADDR + ADDR_START, 0);

    execution_time = 1.0 * (tEnd - tStart) / COUNTS_PER_SECOND;
    printf("Vreme izvrsavanja IP-a: %.6f sekundi\n", execution_time);
    printf("Broj tick-ova za execution: %llu\n", (unsigned long long)(tEnd - tStart));


    // ---------------------------------------------------
    // Čitanje lavirinta iz BRAM-a
    // ---------------------------------------------------
    printf("Lavirint je generisan! Čitam BRAM:\n");

        unsigned int bram_data[SIZE_ROWS*SIZE_COLS];

       for(int i=0;i<SIZE_ROWS*SIZE_COLS;i++){
                   bram_data[i]=Xil_In32(BRAM_ADDR+4*i);

       }
                  int k=0;
                  int maze[SIZE_ROWS][SIZE_COLS];

            for(int i=0;i<SIZE_ROWS;i++){
                for(int j=0;j<SIZE_COLS;j++){
                       maze[i][j]=bram_data[k++];

                }
            }
            printf("\n");
            printf("\t**********IZGENRISANI LAVIRINT************\n");
            printf("\n");
            for(int i=0;i<SIZE_ROWS;i++){
                 for(int j=0;j<SIZE_COLS;j++){

                            if(maze[i][j]==0){
                                printf("*");
                            }else{
                                printf("#");
                            }

                        }
                        printf("\n");
                      }

    cleanup_platform();
    return 0;
}