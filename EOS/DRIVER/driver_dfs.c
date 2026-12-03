#include <linux/slab.h>
#include <linux/module.h>
#include <linux/fs.h>
#include <linux/uaccess.h>
#include <linux/wait.h>
#include <linux/semaphore.h>
#include <linux/sched.h>
#include <linux/fcntl.h> //SIGIO
#include <linux/mm.h>
#include <linux/io.h>
#define MAX_ROWS 50
#define MAX_COL 50
#define DEVICE_NAME "dfs_driver"
#define BUF_SIZE PAGE_ALIGN(MAX_ROWS*MAX_COL) //zaokruzivanje 

MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Driver for DFS");



static int dfs_open(struct inode *i,struct file *f);
static int dfs_close(struct inode *i,struct file *f);
static void dfs_generateMaze(char rows,char cols);
static ssize_t dfs_write(struct file *f,const char __user *buf,size_t count, loff_t *off);
static ssize_t dfs_read(struct file *f, char __user *buf,size_t len,loff_t *off);
static int dfs_fasync(int fd,struct file *file,int mode);
static int dfs_mmap(struct file *f,struct vm_area_struct *vma_s);
static int __init dfs_init(void);
static void __exit dfs_exit(void);



static struct file_operations dfs_driver_fops =   
{
    .owner=THIS_MODULE,
    .open=dfs_open,
    .release = dfs_close,
    .read=dfs_read,
    .write=dfs_write,
    .fasync=dfs_fasync,
    .mmap=dfs_mmap,
};




unsigned int lfsr = 0xACE1u;

unsigned int lfsr_rand(void) {
    unsigned int bit = ((lfsr >> 0) ^ (lfsr >> 2) ^ (lfsr >> 3) ^ (lfsr >> 5)) & 1u;
    lfsr = (lfsr >> 1) | (bit << 15);
    return lfsr;
}
static int ROWS=0,COLS=0;
char maze[MAX_ROWS][MAX_COL];
int major_num;

static char *linear_maze = NULL;
static char *stackX = NULL;
static char *stackY = NULL;



static int ready = 1;//signal spremnosti drjavera(=1 drjaver je slobodan,=0 drajver je zauzet(neka nit ili porces genrise laviritn)
static int done = 0;//signal da je proracun gotov-laviritn izgenerisan(=0 laviritn nije spreman,=1 laviritn je spreman)



static DECLARE_WAIT_QUEUE_HEAD(readQ);
static DECLARE_WAIT_QUEUE_HEAD(writeQ);
static struct semaphore sem;


static struct fasync_struct *async_queue = NULL;


static int dfs_fasync(int fd,struct file *file,int mode){

   return fasync_helper(fd,file,mode,&async_queue);


}

static void dfs_generateMaze(char rows,char cols){

// char stackX[MAX_ROWS * MAX_COL];
 //char stackY[MAX_ROWS * MAX_COL];
char stackTop = -1;//pokazivac na vrh steka
char pravac[4][2] = {
    {0, 1}, // desno
    {0, -1}, // levo
    {1, 0}, // dole
    {-1, 0} // gore
};

char trenutnoX, trenutnoY;
char novoX, novoY;
char trenutniPravac, slucajniPravac;
char tempPravacX, tempPravacY;

   char i=0;
   char j=0;

// Inicijalizacija lavirinta – sve zidovi
     for (i = 0; i < rows; i++) {
     for (j = 0; j < cols; j++) {
	       maze[i][j] = 1;
        }
}

//Oznacavanje pocetne celija
	stackTop++;
	stackX[stackTop] = 0;
	stackY[stackTop] = 0;
	maze[0][0] = 0;
	
//Glavna petlja izvrsavanja DFS algoritam
while (stackTop >= 0) {

//Skidanje sa steka,tj uzimanje zadnje upisane ćelije u stek “memoriju”.Radi na principu LIFO
	
	trenutnoX = stackX[stackTop];
	trenutnoY = stackY[stackTop];
	stackTop--;
	
// Mesanje pravaca,za dobijanje nasumicnosti
  for (trenutniPravac = 0; trenutniPravac < 4; trenutniPravac++) {
  
	slucajniPravac=lfsr_rand() % 4;
	
	tempPravacX = pravac[trenutniPravac][0];
	tempPravacY = pravac[trenutniPravac][1];
	
	pravac[trenutniPravac][0] = pravac[slucajniPravac][0];
	pravac[trenutniPravac][1] = pravac[slucajniPravac][1];
	
	pravac[slucajniPravac][0] = tempPravacX;
	pravac[slucajniPravac][1] = tempPravacY;
}

// Provera susednih celija
     for (trenutniPravac = 0; trenutniPravac < 4; trenutniPravac++) {
     
       //racunanje koordinata nove(susedne) celije
       novoX = trenutnoX + 2 * pravac[trenutniPravac][0];
       novoY = trenutnoY + 2 * pravac[trenutniPravac][1];
       
//provera da li je nova celija u granicama laviritna i da li je neposecena
     if (novoX >= 0 && novoX < rows && novoY >= 0 && novoY < cols && maze[novoX][novoY] == 1) {
     
         //Rusenje zida izmedju celija-trenutne i nove
	maze[novoX - pravac[trenutniPravac][0]][novoY - pravac[trenutniPravac][1]] = 0;
	
	//Nova celija postaje prolaz
	maze[novoX][novoY] = 0;
	
	// Dodavanje nove celije na stek
       stackTop++;
       stackX[stackTop] = novoX;
       stackY[stackTop] = novoY;
}
}
}    
       printk(KERN_INFO "IP JEZGRO JE ZAVRSILO SA GENERISANJEM LAVIRINTA\n");

       // Generisanje je zavrseno,odnosmo drajver postaje slobodan a ip bolok moze da pocen novi proracun(generisanje lavirinta)
       ready = 1;
       done = 1;

      
       wake_up_interruptible(&readQ);
       wake_up_interruptible(&writeQ);
       
       
       
       if (async_queue!=NULL) {
        printk(KERN_INFO "DFS: Saljem SIGIO signal korisnickoj aplikaciji...\n");
        kill_fasync(&async_queue, SIGIO, POLL_IN);
    }
       
}


int dfs_open(struct inode *inode, struct file *file)
{
        printk("DFS OTVOREN");   
	return 0;
}

int dfs_close(struct inode *inode, struct file *file)
{
       dfs_fasync(-1, file, 0); 
       printk("DFS ZAKLOPEN");
	return 0;
}

ssize_t dfs_write(struct file *file, const char __user *user_buf, size_t count, loff_t *ppos)
{
    //Varijavle za rows,cols maze,tj dimenizje.Podaci koje kernel dobiej od korisnika
    char rows_kernel,cols_kernel;

    // Read the image rows and columns from the user buffer
    if (copy_from_user(&rows_kernel,user_buf,sizeof(char)))
    {
        printk(KERN_ALERT "Failed to copy image rows from user space\n");
        return -EFAULT;
    }

    if (copy_from_user(&cols_kernel,user_buf+sizeof(char),sizeof(char)))
    {
        printk(KERN_ALERT "Failed to copy image columns from user space\n");
        return -EFAULT;
    }

    // Ulazimo u kriticnu sekciju
    if (down_interruptible(&sem))
        return -ERESTARTSYS;

    // Cekamo da drajver bude slobodan
    while (ready == 0)
    {
        up(&sem);
        if (wait_event_interruptible(writeQ, (ready == 1)))//nula je uspeh,nenultu je neupshe
           //ovde se ulazi ako je stigao terminisuci signal(ctrl+c) ili kill proces
            return -ERESTARTSYS;
        if (down_interruptible(&sem))
            return -ERESTARTSYS;
    }

  
    ROWS = rows_kernel;
    COLS = cols_kernel;

    // IP BLOK(dfs ip blok) zapocinje proces genrisanje lavirinta
    ready = 0;
    done = 0;

    dfs_generateMaze(rows_kernel,cols_kernel);//ip jezgor  
    
    size_t row, col, idx;
    //linearizacija.Tj prebacivanje maze u jedan veliki niz("memoriju").     
    idx = 0;
    for(row = 0; row < ROWS; row++){
    for(col = 0; col < COLS; col++){
        linear_maze[idx++] = maze[row][col];
    }
    } 

   up(&sem);

    return count;
}

ssize_t dfs_read(struct file *file, char __user *user_buf, size_t count, loff_t *ppos)
{
    size_t bytes_to_read;
    size_t remaining_bytes;
    size_t total_maze_size;
    
    size_t row, col, idx;

    // Ulazimo u kriticnu sekciju
    if (down_interruptible(&sem))
        return -ERESTARTSYS;

    // Cekamo da lavirint bude izgenrisan
    while (done == 0)
    {
        up(&sem);
        if (wait_event_interruptible(readQ, (done == 1)))
            return -ERESTARTSYS;
        if (down_interruptible(&sem))
            return -ERESTARTSYS;
    }

    total_maze_size = ROWS * COLS * sizeof(char);
    
    remaining_bytes = total_maze_size - *ppos;//preostali

    printk(KERN_INFO "ROWS: %d, COLS: %d, total_maze_size: %zu, *ppos: %lld\n",ROWS, COLS, total_maze_size, *ppos);
           
      //linearizacija.Tj prebacivanje maze u jedan veliki niz("memoriju").     
    idx = 0;
    for(row = 0; row < ROWS; row++){
    for(col = 0; col < COLS; col++){
        linear_maze[idx++] = maze[row][col];
    }
    }


    if (remaining_bytes <= 0)
    {
        printk(KERN_INFO "No more data to read (EOF)\n");
        up(&sem);
        return 0;
    }

    bytes_to_read = count;
    
    if (bytes_to_read > remaining_bytes)
        bytes_to_read = remaining_bytes;

    printk(KERN_INFO "Copying %zu bytes to user space\n", bytes_to_read);

    if (copy_to_user(user_buf,linear_maze+*ppos,bytes_to_read))
    {
        printk(KERN_ALERT "Failed to copy maze to user space\n");
        up(&sem);
        return -EFAULT;
    }

    *ppos += bytes_to_read;

    up(&sem);

    return bytes_to_read;
}


static int dfs_mmap(struct file *f,struct vm_area_struct *vma_s){

   long length=vma_s->vm_end-vma_s->vm_start;
   long pfn;
   
    //ne dozvoljavamo da user mapira vise nego sto smo alocirali
    if(length>BUF_SIZE){
      
       printk(KERN_ERR "Trying to mmap more space than it's allocated\n");        
         return -EINVAL;
          
     }   
     
     //izracunavanje pfn(page frame number)
     pfn=virt_to_phys(linear_maze)>>PAGE_SHIFT;//prevodjenje kernel virtuelen adrese u hardversku adresu
     
     //mapiranje fizicke u korisnki virtuelni prosot
     if(remap_pfn_range(vma_s,vma_s->vm_start,pfn,length,vma_s->vm_page_prot)){
           
           printk(KERN_ERR "remap_pfn_rangde neuspesan\n");
     }


   printk(KERN_INFO "Uspesno mapirano %lu bajtova",length);

   return 0;
}







static int __init dfs_init(void){

   major_num = register_chrdev(0,DEVICE_NAME,&dfs_driver_fops); //drajver se prijavljuje kernelu.Daje mu jedinstveni id
                              //jmbg,ime pod kojim ga registruej os,funkcije koje treba da pozvia
                              //0 je znak kernelu da mi dodeli major broj dinamicki
   
   if (major_num < 0)
    	{
        	printk(KERN_ALERT "Failed to register a major number\n");
        	return major_num;
    	}
    	
    	
    	//Alokacija linear_maze na HIP-u
    linear_maze = kzalloc(BUF_SIZE,GFP_KERNEL);//popunjavanjae(kao u vhdl resize)
    if (!linear_maze) {
        printk(KERN_ALERT "DFS: Nema dovoljno memorije za linear_maze!\n");
        unregister_chrdev(major_num, DEVICE_NAME);
        return -ENOMEM;
    }

    //Alokacija stackX na HIP-u
    stackX = kmalloc(MAX_ROWS * MAX_COL * sizeof(char), GFP_KERNEL);
    if (!stackX) {
        printk(KERN_ALERT "DFS: Nema dovoljno memorije za stackX!\n");
        kfree(linear_maze);                         // Cistimo ono sto je uspelo pre
        unregister_chrdev(major_num, DEVICE_NAME);  // Odregistrujemo drajver
        return -ENOMEM;
    }

    //Alokacija stackY na HIP-u
    stackY = kmalloc(MAX_ROWS * MAX_COL * sizeof(char), GFP_KERNEL);
    if (!stackY) {
        printk(KERN_ALERT "DFS: Nema dovoljno memorije za stackY!\n");
        kfree(stackX);                              // Cistimo stackX
        kfree(linear_maze);                         // Cistimo linear_maze
        unregister_chrdev(major_num, DEVICE_NAME);  // Odregistrujemo drajver
        return -ENOMEM;
    }

    // Inicijalizacija semafora i flegova za sinhronizaciju
    sema_init(&sem, 1);
    ready = 1;
    done = 0;
    
   
    printk(KERN_INFO "DFS: Drajver uspesno ucitan sa Major brojem %d\n", major_num);
    return 0;
    
}



static void __exit dfs_exit(void){
   
    kfree(stackY);
    kfree(stackX);
    kfree(linear_maze);

    // Odregistracija drajvera iz kernela
    unregister_chrdev(major_num, DEVICE_NAME);

    printk(KERN_INFO "DFS: Drajver je uspesno uklonjen.\n");


}

module_init(dfs_init);
module_exit(dfs_exit);

MODULE_AUTHOR ("Y24-G08");
MODULE_DESCRIPTION("Test Driver for DFS alghorithm.");
MODULE_ALIAS("DFS");
