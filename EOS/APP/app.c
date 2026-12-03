#define _GNU_SOURCE

#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <unistd.h>
#include<signal.h>
#include <string.h>
#include<sys/mman.h>

#define DEVICE_PATH "/dev/dfs_driver"
#define MAX_ROWS 25
#define MAX_COL 25
#define TOTAL_ALLOC_SIZE (MAX_ROWS*MAX_COL)

int podaci_spremni=0;


void sigio_handler(int signo){
    if(signo==SIGIO){
        podaci_spremni=1;
    }

}



void postavi_diodu(int stanje){

     if(stanje){
         
         printf("UPALJENA DIODA\n");
     }else{
         
         printf("UGASENA DIODA\n");
     }
          fflush(stdout);
}


int main(){


    int fd;
    char dims[2];//privremeni bafer za pakovanje dva bajta(rows i cols) pre slanja f-ji write.PAKET PODATAKA.
    char rows=3;
    char cols=3;
    struct sigaction action;
    //signal(SIGIO,sigio_handler);//registracija signala
                
   // int total_bytes = rows * cols;
    //char *maze_buffer = malloc(total_bytes);

    //if (!maze_buffer) {
      //  perror("Greska pri alokaciji memorije u user-space-u");
        //return 1;
    //}

   //Otvaranje drajvera
    fd = open(DEVICE_PATH, O_RDWR);
    if (fd < 0) {
        perror("Greska pri otvaranju /dev/dfs_driver!");
        //free(maze_buffer);
        return 1;
    }
    printf("[USER] Uspesno otvoren %s\n", DEVICE_PATH);
        
        
        //memorijkso mapiranje
        char *maze_buffer=(char *)mmap(NULL,TOTAL_ALLOC_SIZE,PROT_READ | PROT_WRITE,MAP_SHARED,fd,0);
        
        if(maze_buffer==MAP_FAILED){
            perror("Greska pri mmap mapiranju\n");
            close(fd);
            return 1;
        }
        printf("Memorija uspesno mapurana (mmap)\n");
        
         memset(&action, 0, sizeof(action));
         action.sa_handler=sigio_handler;//postavljanje adese handler f-je koja se izvrsava kada se desi sigio
         sigaction(SIGIO,&action,NULL); //povezivanje sigio sa handlerom
         fcntl(fd,F_SETOWN,getpid());//registrujemo id procesa da bi drajver znao kome salje sigio
         fcntl(fd,F_SETFL,fcntl(fd,F_GETFL)|O_ASYNC);//asinhroni rezim turn on(okida fasync)
        
        
      //Slanje dimenzija (dfs_write)
    dims[0] = rows;
    dims[1] = cols;
    
    printf("[USER] Saljem dimenzije drajveru: %d x %d...\n", rows, cols);
    ssize_t bytes_written = write(fd, dims, 2);
    
     if (bytes_written < 0) {
        perror("Greska pri upisu u drajver");
        munmap(maze_buffer,TOTAL_ALLOC_SIZE);
        close(fd);
        free(maze_buffer);
        return 1;
    }  


     printf("[USER] Zahtev poslat!Aplikacija mzoe da radi druge stavri,Npr da pali i gasi diodu\n");
     
     int stanje_diode=0;
     while(!podaci_spremni){
        
        stanje_diode=!stanje_diode;
        postavi_diodu(stanje_diode);
        usleep(300000);
   
     
    }

   printf("DRAJVER JE POSLAO OBASVESTENJE-SIGIO SIGNAL PRIMLJEN\n");



      //Citanje izgenerisanog lavirinta (dfs_read)
    //printf("[USER] Citam lavirint iz drajvera...\n");
    //ssize_t bytes_read = read(fd,maze_buffer,total_bytes);
    
    //if (bytes_read < 0) {
      //  perror("Greska pri citanju iz drajvera");
        //close(fd);
        //free(maze_buffer);
        //return 1;
   // }
   // printf("[USER] Procitano %zd bajtova.\n\n", bytes_read);

    printf("Citanje lavirinta iz mmap deljene memroije\n");
    //Crtanje laviritna
    printf("=== GENERISANI LAVIRINT (%d x %d) ===\n\n", rows, cols);
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            char val = maze_buffer[i * cols + j];
            if (val == 1) {
                printf("#"); // Zid
            } else {
                printf("."); // PUt
            }
        }
        printf("\n");
    }
    printf("\n=====================================\n");
    
    munmap(maze_buffer,TOTAL_ALLOC_SIZE);
    close(fd);
    //free(maze_buffer);

return 0;
}
