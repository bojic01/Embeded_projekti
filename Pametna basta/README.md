# Pametna bašta (Smart Garden)

Projekat predstavlja sistem za automatizovanu pametnu baštu razvijen na **Raspberry Pi 4** platformi. Kroz razvijeni **Qt** grafički interfejs (GUI), korisnik može da prati očitavanja sa senzora temperature, vlažnosti zemljišta i nivoa osvetljenja u realnom vremenu. Pored nadzora, sistem omogućava automatsko upravljanje aktuatorima (zalivanje, ventilacija i osvetljenje) na osnovu unapred podešenih pragova ili ručno zadatih parametara.

## Neophodno za pokretanje

**1. Hardver:**
*   **Raspberry Pi 4** (sa podignutim operativnim sistemom, npr. Raspberry Pi OS).
*   **Senzori i moduli:** PCF8591 AD konvertor (preko I2C magistrale), LM35 (senzor temperature), LDR (fotootpornik), i senzor vlažnosti zemljišta.
*   **Aktuatori:** Vodena pumpa, ventilator i sijalica (u okviru ovog projekta, njihov rad je uspešno simuliran pomoću LED dioda na protobordu).

**2. Softver i biblioteke:**
*   **Qt** razvojno okruženje (Qt 5 ili noviji) i `qmake` alat.
*   **wiringPi** biblioteka (neophodna za rad sa GPIO pinovima i I2C komunikaciju).
*   **GCC** kompajler i `make` alat.
*   *(Napomena: Potrebno je omogućiti I2C interfejs na Raspberry Pi sistemu putem `raspi-config` alatke).*
