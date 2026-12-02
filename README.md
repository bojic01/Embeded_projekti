# Embeded_projekti
 &nbsp;&nbsp; Ovaj repozitorijum sadrzi projekte radjene tokom studija. Svaki projekat se nalazi u zasebnom folderu sa izvornim kodom, dokumentacijom i uputstvom za pokretanje.
  
## Pregled projekata
  1. Hardverski akcelerator DFS (eng. Depth-First Search) algoritma namenjenog procesu generisanja lavirinata
  2. Autonomno vozilo za pracenje izvora svetlosti
  3. Opticki alarmni sistem
  4. Pametna basta

# Hardverski akcelerator DFS algoritma namenjenog procesu generisanja lavirinata
  &nbsp;&nbsp;Glavni cilj ovog projekta je bilo da se DFS algoritam koji se koristi u procesu generisanja lavirinata realizuje u hardveru - FPGA platformi. Ceo proces razvoja digitalnog sistema je tekao kroz 4 faze:\
    1. ESL (eng. Electronic System Level) faza\
    2. RTL (eng. Register transfer level) faza\
    3. UVM faza\
    4. Softverska faza
  ## ESL FAZA  
 &nbsp;&nbsp; **ESL faza** predstavlja modelovanje sistema na visokom nivou apstrakcije. Prvi korak je bio definisanje specifikacije sistema, odnosno sta sistem treba da radi, sta su mu ulazi a sta izlazi, koja su mu ogranicenja itd. Sledeci korak je bio kreiranje izvrsne specifikacije u jeziku visokog nivoa (C/C++) kako bi proverili simulacijom da li napisani kod radi onako kako je definisano specifikacijom. Treci korak je bio profajliranje napisanog koda pomocu valgrind (tacnije njegovog alata callgrind) kako bi pronasli uska grla, odnosno funkcije koje trose najveci broj procesorskih instrukcija. Dobijeni rezultati su pokazali da najveci deo procesorskih instrukcija odlazi na izvrsavanje funkcije koja generise lavirint primenom pomenutog algoritma, i na osnovu toga je doneta odluka da ta funkcionalnost bude implementirana u hardveru, dok ostale funkcionalnosti kao sto su resavanje lavirinata primenom A* algoritma, prikaz lavirinata mogu da se izvrsavaju u softveru. Time je zavrsen deo vezan za particionisanje, gde je doneta odluka sta ide u hardver a sta u softver. Nakon toga na scenu stupa virtuelna platforma.\
  &nbsp;&nbsp;Virtuelna platforma predstavlja softverski model celokupnog sistema, koji omogucava kompletnu simulaciju SoC (eng. System on Chip) na racunaru bez potrebe za fizickim hardverom. Glavni razlog za ovaj pristup lezi u potrebi za efikasnijim razvojem sistema. Ona je implementirana u C++ programskom jeziku pomocu systemC biblioteke. Komunikacija izmedju komponenti odvija se pomocu TLM protokola.\
  &nbsp;&nbsp;Nakon sto je virtuelnom platformom potvrdjena ispravnost celokupnog sistema, preslo se na **RTL fazu** u kojoj je hardverski deo sistema opisan na nivou registara i implementiran na FPGA platformi.
## RTL FAZA   
  &nbsp;&nbsp; U okviru ove faze uradjeno je prevodjenje algoritma, koji je implementiran u virtuelnoj platformi tj HARD komponente koja se nalazi unutar nje, u digitalno kolo tj hardver. U tu svrhu koriscena je RT (eng Register Transfer) metodologija.\
  &nbsp;&nbsp; Prilikom primene pomenute metodologije potrebno je ispostovati 5 koraka koji ova metodologija nalaze:\
  &nbsp;&nbsp;&nbsp;&nbsp; 1. Sve petlje definisane u algoritmu se menjaju sa if-goto naredbama\
  &nbsp;&nbsp;&nbsp;&nbsp; 2. Definisanje interfejsa digitalnog sistema\
  &nbsp;&nbsp;&nbsp;&nbsp; 3. Kreiranje controlpath-a\
  &nbsp;&nbsp;&nbsp;&nbsp; 4. Kreiranje datapath-a\
  &nbsp;&nbsp;&nbsp;&nbsp; 5. Pisanje VHDL modela\
  &nbsp;&nbsp; Hardver koji se projektuje treba da izgeneise lavirint i shodno tome prilikom definisanja interfejsa potrebno je imati interfejs za redove i kolone. Sama struktura koju hardver izgenrise je prevelika za skladistenje u registrima pa je odluceno da ce taj rezultat biti smesten u BRAM memoriju. Takodje, algoritam radi i sa strukturom stack ( u njoj se nalaz cvorovi koji cekaju na obradu) koja je velika i ona ce takodje biti implementirana kao BRAM memorija. Na osnou ovoga, moze se zakljucti da hardver pored interfejsa za redove i kolone mora imati interfejs za komunikaciju sa pomenutim memorijama.\
  &nbsp;&nbsp;Controlpath modul zadaje redosled izvrsavanja operacija, dok datapath modul sluzi da izvrsava proracune gde se svaka promenljiva definisana u softverskoj izvedbi mapira u registre, a sve opereacija nad tim promenljivama na odgovarajuce funkcionalne jedinice ( sabiraci, mnozaci..).\
  &nbsp;&nbsp; Kada su ova dva modula kreiran, moze se pristupiti pisanju VHDL modela. Ispravnost sistema je ispitana pomocu testbench-a.\
  &nbsp;&nbsp; Da bi ovako projektovani hardver mogao da komunicira sa procesorom, iskoriscen je AXI Lite interfejs. To znaci da pored pomenutih interfejsa sistem treab opremiti i sa AXI interfejsima. Ispranost sistem je ponovo ispitana pomocu tetsbench-a.\
  &nbsp;&nbsp; Nakon uspesne provere sistema, projektovani sistem se pakuje u jedinstevno IP jezgro koje se integrise u zynq platformu, koristeci vivado ip integrator. \
  &nbsp;&nbsp; Projektovano ip jezgro predstavlja logicki dizajn koji je potrebno prevesti u  fizicku strukutur fpga cipa. Ovaj proces obuhvata sintezu i implementaciju. Nakon toga analiziraju se rezultati dobijeni pomocu pomenutih analzia tj analizira se utrosenost hardverskih resursa, kriticna putanja i max frekvencija rada sistema. Pored pomenutih parametra bilo je potrebno definisati jos dva parametra koja definisu svaki digitalni sistem a to su propusna moc i kasnjenje.\
  &nbsp;&nbsp; Kada su zavrsene ove analize pristupilo se genrisanju bitstream-a i progreamiraje ploce u Vitis-u pomocu jednostane bare-metal aplikacije, cime je potvrdjeno da kompletan sistem radi onako kako se od njega ocekuje.
  ## UVM FAZA
  &nbsp;&nbsp; Ova faza se fokusira na funkcionalnu verifikaciju hardverskog IP jezgra razvijenog u drugoj fazi. Kreirano verifikaciono okruzenje koristi UVM (eng. Universal Verification Metodology) metodologiju i SystemVerilog jezik, kako bi se osigurala i potvrdila tacnost IP jezgra. Okruzenje je zasnovano na referentnom modelu, koji je zapravo C++ kod razvijen u prvoj fazi projektna u okviru virtuelne platforme. Glavna ideja je da podaci koji se citaju iz memorije gde se nalazi laviritn, monitor njih sakuplja i salje scoreboardu. Unutar scoreboarda vrsi se provera podataka koji se dobiju iz memorije i podataka koji izgenrise referentni model. Ako se podaci poklapaju verifikacija je uspesna, u suprotnom verifikacija nije uspesna. Takodje ovde su dodati i regresioni testovi, koji omogucavaju da se sto vise laviritnata ispita cime se postize veci procenat pokrivenosti i povecava se uspesnost verifikacije.
## SOFTVERSKA FAZA
&nbsp;&nbsp;Četvrta faza projekta obuhvata razvoj Linux drajvera i korisničke aplikacije za projektovani hardver. Osnovna uloga drajvera je prijem parametara potrebnih za generisanje lavirinta, pokretanje algoritma i omogućavanje pristupa dobijenom rezultatu. Za komunikaciju sa IP jezgrom definisan je skup registara preko kojih se prosleđuju osnovni parametri, kao što su broj redova i kolona, signal za pokretanje rada i signal koji označava da je hardver završio proračune. Ovi registri su dostupni preko AXI-Lite magistrale i čine osnovni interfejs za konfiguraciju i kontrolu hardvera. Lavirint koji hardver generiše smešta se u memorijski prostor predviđen za čuvanje rezultata. Za pristup ovom memorijskom prostoru iz korisničke aplikacije koristi se mehanizam memorijskog mapiranja, čime je omogućeno direktno pristupanje memoriji lavirinta bez kopiranja podataka između korisničkog i kernel prostora. Drajver pri tome obezbeđuje odgovarajuće mapiranje i pristup memorijskom prostoru. Korisnička aplikacija predstavlja softverski deo sistema koji omogućava slanje potrebnih parametara i preuzimanje rezultata za dalju obradu.

# Autonomno vozilo za pracenje izvora svetlosti
&nbsp;&nbsp;Ovaj projekat predstavlja razvoj autonomnog robotskog sistema realizovanog na mikrokontroleru **dsPIC30F4013**.Osnovna funkcija sistema je autonomno kretanje i praćenje izvora svetlosti u realnom vremenu, uz istovremeno praćenje okoline i detekciju prepreka. Sistem je zamišljen kao kompaktna, integrisana celina u kojoj hardverska arhitektura i upravljački algoritmi rade u sinhronizaciji kako bi se obezbedilo glatko i precizno kretanje vozila.

&nbsp;&nbsp;Kao centralni deo sistema korišćen je mikrokontroler dsPIC30F4013. Da bi vozilo moglo da prati svetlost, na njega je povezano četiri fotootpornika (LDR) postavljena sa sve četiri strane vozila (napred, nazad, levo i desno). Pošto se otpor fotootpornika menja u zavisnosti od količine svetlosti koja pada na njih, ti analogni signali se konstantno čitaju preko 12-bitnog A/D konvertora. Na osnovu razlike u osvetljenju između pojedinih senzora, program u mikrokontroleru određuje u kom smeru treba ići i generiše odgovarajuće PWM (Pulse Width Modulation) signale.

&nbsp;&nbsp;Ti PWM signali se dalje šalju na L298N drajver motora, koji na osnovu njih upravlja DC motorima. Na ovaj način vozilo skreće ka izvoru svetlosti, a brzina kretanja zavisi od toga koliko je svetlo jako. Pored praćenja svetlosti, u sistem smo dodali i dva ultrazvučna senzora (HC-SR04) kako bi vozilo moglo da detektuje prepreke. Mikrokontroler šalje trigger impuls, a zatim preko internih tajmera meri koliko traje echo signal, na osnovu čega se računa udaljenost do objekta ispred vozila.

&nbsp;&nbsp;Što se tiče same izrade, projektovali smo i fizički napravili dve štampane ploče u Altium Designer-u – jednu za napajanje i drugu za glavnu logiku. Sistem se napaja sa 9V baterije, a napon se stabilizuje na potrebnih 5V pomoću 7805 regulatora. Za bežičnu komunikaciju i prenos podataka iskorišćeni su HC-05 Bluetooth modul i MAX232 kolo za serijsku vezu. Kompletan firmver je napisan u C jeziku u MPLABX okruženju, a za programiranje samog čipa korišćen je PICkit 2 programator.

# Opticki alarmni sistem
&nbsp;&nbsp;Sistem je realizovan kao elektronsko kolo koje detektuje prekid laserskog snopa i kao reakciju aktivira zvučnu signalizaciju (zujalicu). Osnovni princip rada zasniva se na laserskom modulu koji konstantno usmerava svetlost na fotootpornik (LDR). Kada snop nesmetano pada na LDR, njegova otpornost je veoma mala. U momentu kada se laserski snop prekine (prolaskom objekta ili osobe), otpornost fotootpornika naglo raste, što menja napon u naponskom razdelniku i pokreće dalju obradu signala.

Taj promenljivi naponski signal dovodi se na ulaz operacionog pojačavača LM358, koji u ovom kolu ima ulogu komparatora. Kada dođe do prekida laserskog snopa, izlaz operacionog pojačavača menja svoje stanje i dovodi NPN tranzistor (BC547) u zakočenje. Kada tranzistor prestane da provodi, napon na njegovom kolektoru raste do vrednosti napajanja. Upravo taj skok napona predstavlja triger signal koji se dovodi na pin 2 tajmera NE555.

Kao centralna komponenta za generisanje alarma, NE555 tajmer je povezan u bistabilnom režimu rada. Kada napon na njegovom triger ulazu padne ispod 1/3 napona napajanja, tajmer se okida i na svom izlazu daje visok naponski nivo koji aktivira zujalicu. Zujalica ostaje uključena sve dok se ručno ne pritisne taster za reset, koji resetuje tajmer. Važno je napomenuti da reset taster vraća sistem u početno stanje samo ako je laserski snop u međuvremenu ponovo uspostavljen na LDR-u; u suprotnom, alarm ostaje aktivan. 

Kompletan sistem se napaja pomoću baterije od 9V, što je sasvim dovoljno za stabilan rad lasera, fotootpornika, integrisanih kola i zujalice. U okviru projektovanja, u Altium Designer-u je nacrtana kompletna električna šema i dizajnirana štampana ploča (PCB). Pre fizičke realizacije prototipa, funkcionalnost kola je detaljno verifikovana kroz simulacije u online alatima kao što je Falstad, a zatim je kolo uspešno povezano i testirano na protobordu. Konačno testiranje obuhvatilo je merenja u realnim uslovima pomoću osciloskopa, gde su praćeni naponski nivoi na ključnim tačkama u kolu (na ulazu i izlazu operacionog pojačavača, na kolektoru tranzistora i na izlazu NE555 tajmera), kako bi se potvrdilo da sistem ispravno reaguje na prekid laserskog snopa.

# Pametna basta
Sistem predstavlja automatizovanu pametnu baštu razvijenu na **Raspberry Pi 4** platformi, sa ciljem da olakša i unapredi proces gajenja biljaka kroz kontinuirano praćenje uslova u okruženju. Kao centralna jedinica zadužena za obradu podataka i upravljanje, korišćen je Raspberry Pi 4, dok je hardverska realizacija izvršena na protobordu. Pošto Raspberry Pi poseduje samo digitalne GPIO pinove, za akviziciju analognih signala sa senzora iskorišćeno je **PCF8591** integrisano kolo. Ovo kolo sadrži 8-bitni A/D konvertor i sa mikroračunarom komunicira putem I2C magistrale, omogućavajući očitavanje vrednosti sa senzora temperature (LM35), fotootpornika (LDR) i senzora vlažnosti zemljišta.

Softverski deo sistema u potpunosti je napisan u **C/C++** jeziku uz korišćenje *wiringPi* biblioteke za direktnu interakciju sa hardverom, dok je za korisnički interfejs iskorišćen **Qt** okvir. Prilikom očitavanja podataka sa AD konvertora, u softveru je implementirana obrada tzv. *dummy* vrednosti. Naime, zbog vremena potrebnog multiplekseru da se prebaci na željeni analogni ulaz i stabilizuje signal, prvo očitavanje se odbacuje, a drugo se uzima kao validno. Sama obrada sirovih podataka zahteva inženjerski pristup; očitana 8-bitna vrednost (0–255) za LM35 senzor prevodi se u napon (0–3.3V), a zatim u stepene Celzijusa, koristeći linearnu zavisnost senzora gde svaki stepen odgovara porastu napona od 10mV. Kod senzora vlažnosti zemljišta, vrednosti su kalibrisane empirijskim putem, gde očitavanje 145 predstavlja potpuno suvo zemljište (0%), a 255 maksimalnu vlažnost (100%). Softver zatim vrši linearnu interpolaciju između ove dve tačke kako bi korisniku prikazao tačan procenat vlažnosti.

Na osnovu prikupljenih podataka, sistem automatski upravlja aktuatorima na osnovu unapred definisanih pragova. Zbog praktičnih ograničenja u trenutku izrade, rad vodene pumpe, ventilatora i osvetljenja uspešno je simuliran pomoću LED dioda na protobordu. Razvijeni Qt GUI omogućava korisniku da u realnom vremenu prati očitavanja svih senzora, ali i da vrši podešavanja radnih parametara sistema. Kroz aplikaciju je moguće definisati graničnu temperaturu na kojoj se aktivira ventilator, brzinu rada ventilatora, jačinu svetlosti i vremenski interval uključivanja osvetljenja, kao i prag vlažnosti zemljišta koji pokreće automatsko zalivanje. Na ovaj način, sistem funkcioniše kao zatvorena upravljačka petlja koja održava optimalne uslove za biljku bez potrebe za stalnim ljudskim nadzorom.




  
  



  
  
