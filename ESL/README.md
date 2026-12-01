## O projektu
&nbsp;&nbsp;&nbsp; Ovaj folder sadrži ESL (Electronic System Level) model hardverskog akceleratora za generisanje lavirinata primenom DFS algoritma. 
## Sadrzaj foldera
&nbsp;&nbsp; 1. SPECIFIKACIJA - ovde se nalazi izvrsni model sistema napisan u C++ programskom jeziku, kojim je potvrdjeno da sistem radi onako kako se od njega ocekuje.\
&nbsp;&nbsp; 2. VIRTUELNA_PLATFORMA - ovde se nalaze kodovi komponenti koje cine virtuelnu platformu.\
&nbsp;&nbsp; 3. DOKUMENTACIJA - detaljan opis implementacije i dobijeni rezultati na esl nivou.
## Kako pokrenuti program
&nbsp;&nbsp;Pre nego sto se predje na objasnjavanje kako da se pokrene ovaj program, potrebno je imati intsaliran g++ kompajler, alat make, valgrind alat za profajliranje i systemC biblioteku koja je neophodna jer je pomocu nje modelovan sistem (virtuelna platforma). Preporuka je da se sve ovo radi na Linux operativnom sistemu, zbog jednostavnosti a i dalja objasnjenja se odnose na pokrertanje programa na pomenutom sistemu.
## Pokretanje profajliranja
&nbsp;&nbsp; Nakon instaliranja neophodnih alata i biblioteka, potrebno je klonovati ovaj repozitorijum. Potom je potrebno doci u klonovani folder (ESL folder). Da bi se pokrenulo profajliranje koda potrebno je u okviru esl foldera preci u folder koji se zove specifikacija i pozvati komandu **make visualize** iz terminala. Kada se ova komanda izvrsi pokrece se graficki prikaz koji olaksava korisniku da poredi dobijene rezultate. Na ovom mestu je vazno napomenuti da ako hocemo da dobijemo prikaz u obliku grafika potrebno je pre pokretanja **make visualize** intsalirati program **kcachegrind**.\
## Pokretanje virtuelne platforme
&nbsp;&nbsp;U okviru ESL foldera potrebno je preci u folder koji se zove VIRTUELNA_PLATFORMA, i pozvati komandu make iz terminala. Kada se izvrsi ova funkcija pottrebno je pozvati komandu ./main i korisnik dobija ispis na terminalu da unese dimenzije lavirinta koje zeli da hardver generise a da sofrver resi. Kada korsinik zavrsi sa unosom dimenziija i pokrene program kao rezultat se dobije se prikaza lavirinta koji hardver izgenrise a softver resi.

