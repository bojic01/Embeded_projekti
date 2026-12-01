# Embeded_projekti
 &nbsp;&nbsp; Ovaj repozitorijum sadrzi projekte radjene tokom studija. Svaki projekat se nalazi u zasebnom folderu sa izvornim kodom, dokumentacijom i uputstvom za pokretanje.
  
## Pregled projekata
  1. Hardverski akcelerator DFS (eng. Depth-First Search) algoritma namenjenog procesu generisanja lavirinata
  2. Autonomno vozilo za pracenje izvora svetlosti
  3. Opticki alarmni sistem
  4. Pametna basta

## Hardverski akcelerator DFS algoritma namenjenog procesu generisanja lavirinata
  &nbsp;&nbsp;Glavni cilj ovog projekta je bilo da se DFS algoritam koji se koristi u procesu generisanja lavirinata realizuje u hardveru - FPGA platformi. Ceo proces razvoja digitalnog sistema je tekao kroz 4 faze:\
    1. ESL (eng. Electronic System Level) faza\
    2. RTL (eng. Register transfer level) faza\
    3. UVM faza\
    4. Softverska faza
  ## ESL FAZA  
 &nbsp;&nbsp; **ESL faza** predstavlja modelovanje sistema na visokom nivou apstrakcije. Prvi korak je bio definisanje specifikacije sistema, odnosno sta sistem treba da radi, sta su mu ulazi a sta izlazi, koja su mu ogranicenja itd. Sledeci korak je bio kreiranje izvrsne specifikacije u jeziku visokog nivoa (C/C++) kako bi proverili simulacijom da li napisani kod radi onako kako je definisano specifikacijom. Treci korak je bio profajliranje napisanog koda pomocu valgrind (tacnije njegovog alata callgrind) kako bi pronasli uska grla, odnosno funkcije koje trose najveci broj procesorskih instrukcija. Dobijeni rezultati su pokazali da najveci deo procesorskih instrukcija odlazi na izvrsavanje funkcije koja generise lavirint primenom pomenutog algoritma, i na osnovu toga je doneta odluka da ta funkcionalnost bude implementirana u hardveru, dok ostale funkcionalnosti kao sto su resavanje lavirinata primenom A* algoritma, prikaz lavirinata mogu da se izvrsavaju u softveru. Time je zavrsen deo vezan za particionisanje, gde je doneta odluka sta ide u hardver a sta u softver. Nakon toga na scenu stupa virtuelna platforma.\
  &nbsp;&nbsp;Virtuelna platforma predstavlja softverski model celokupnog sistema, koji omogucava kompletnu simulaciju SoC (eng. System on Chip) na racunaru bez potrebe za fizickim hardverom. Glavni razlog za ovaj pristup lezi u potrebi za efikasnijim razvojem sistema. Ona je implementirana u C++ programskom jeziku pomocu systemC biblioteke. Komunikacija izmedju komponenti odvija se pomocu TLM protokola.\
  &nbsp;&nbsp;Nakon sto je virtuelnom platformom potvrdjena ispravnost celokupnog sistema, preslo se na **RTL fazu** u kojoj je hardverski deo sistema opisan na nivou registara i implementiran na FPGA platformi.\
## RTL FAZA   
  ddddd
  



  
  
