# Hardverski akcelerator DFS algoritma

Projekat predstavlja hardverski akcelerator DFS (Depth-First Search) algoritma za generisanje lavirinta na Zynq FPGA platformi. Softverski algoritam iz C jezika preveden je u digitalno kolo primenom RT metodologije i opisan u VHDL-u, dok je celokupno rešenje upakovano u IP jezgro sa AXI interfejsom za komunikaciju sa procesorskim sistemom. Za potrebe verifikacije i upravljanja hardverom razvijena je bare-metal aplikacija u Vitis okruženju.

## Neophodni alati i hardver

Da biste pokrenuli ovaj projekat, potrebno je da imate:
*   **Xilinx Vivado** (verzija koja podržava Zynq-7000 porodicu. Preporuka je 2020.2 verzija).
*   **Xilinx Vitis** (koji se automatski instalira zajedno sa Vivado okruženjem).
*   **FPGA razvojnu ploču** (projekat je razvijen i testiran za Zybo Zynq-7000 ploču).

## Kako pokrenuti

**1. Hardverski deo (Vivado):**
*   Otvorite Vivado i u Tcl konzoli pokrenite priloženu skriptu iz foldera `SCRIPT` (npr. `source build.tcl`). Ova skripta će automatski kreirati projekat, ubaciti HDL kodove, primeniti XDC constraint fajlove i pokrenuti sintezu i implementaciju.
*   Nakon uspešne implementacije, generišite bitstream i eksportujte hardversku platformu (XSA fajl) za Vitis.

**2. Softverski deo i testiranje (Vitis):**
*   Otvorite Vitis i napravite novu platformu na osnovu eksportovanog XSA fajla.
*   Napravite novi bare-metal aplikacioni projekat i u njega importujte kod iz foldera `SOFTWARE`.
*   Povežite vašu Zynq ploču sa računarom putem USB kabla.
*   U Vitis-u pokrenite kompajliranje i programiranje ploče (Program FPGA), a zatim pokrenite aplikaciju (Run) koja će testirati rad hardverskog akceleratora.

*(Napomena: Za simulaciju kola pre sinteze, u Vivado okruženju možete pokrenuti testbench fajlove koji se nalaze u folderu `TB`)*

## Struktura repozitorijuma

- `DOKUMENTACIJA/` — Detaljna projektna dokumentacija (teorijska osnova i RT metodologija)
- `HDL/` — VHDL kodovi (BRAM memorije, LFSR registar za generisanje nasuumincih brojeva, AXi kontroler, DFS kompoenta, top modeli...)
- `SCRIPT/` — Tcl skripta za automatsko kreiranje i pokretanje Vivado projekta
- `SOFTWARE/` — C kod za bare-metal aplikaciju u Vitis-u (testiranje sistema)
- `TB/` — Testbench fajlovi za hardversku simulaciju
- `XDC/` — Constraint fajlovi (vremenska ograničenja)
