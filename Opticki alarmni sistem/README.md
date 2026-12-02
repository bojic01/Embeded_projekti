# Optički alarmni sistem

Sistem predstavlja elektronsko kolo koje detektuje prekid laserskog snopa i kao reakciju aktivira zvučnu signalizaciju. Kada laserski snop prestane da pada na fotootpornik (LDR), kolo pokreće NE555 tajmer koji uključuje zujalicu. Alarm ostaje aktivan sve dok se snop ponovo ne uspostavi i ručno ne pritisne taster za reset.

## Kako pokrenuti simulaciju

Za pokretanje ovog projekta nije potrebno instalirati nikakav softver na računar, već je dovoljan samo veb pretraživač. 

**Neophodno je imati:**
- Pristup internetu i veb pretraživač (Chrome, Firefox, Edge).
- Fajl **`laser_security_system.circuitjs.txt`** koji se nalazi u ovom repozitorijumu.

**Koraci za pokretanje:**
1. Otvorite sajt [Falstad Circuit Simulator](https://www.falstad.com/circuit/).
2. U gornjem meniju kliknite na **File** -> **Import from Text...**.
3. Otvorite priloženi **`laser_security_system.circuitjs.txt`** fajl u bilo kom tekst editoru (npr. Notepad), kopirajte ceo njegov sadržaj i nalepite ga u prozor koji se otvorio na sajtu.
4. Kliknite na **OK**. 
5. Kolo će se automatski učitati i simulacija će započeti. Možete kliknuti na taster za reset ili prekinuti snop (klikom na prekidač u simulaciji) kako biste videli kako alarm reaguje.

## Fizička realizacija (opciono)

Ukoliko želite da ovo kolo napravite u realnosti, biće vam potrebni:
- Protobord i spojne žice (kablovi).
- Elektronske komponente: NE555, LM358, BC547 tranzistor, fotootpornik (LDR), laser, zujalica, potenciometar, taster, kondenzator (100nF) i otpornici.
- Baterija od 9V za napajanje.
- Električna šema kola nalazi se u tehničkoj dokumentaciji.

## Dokumentacija

Detaljno objašnjenje principa rada, analiza svih korišćenih komponenti, proračuni i rezultati testiranja u realnim uslovima (pomoću osciloskopa) dostupni su u tehničkoj dokumentaciji


