# aboutme
A very simple and useless (therefore indispensable !) shell script about you !
Put it in your .bash_profile and enjoy !

---- 

```bash
root@pi5:~# ./aboutme.sh
Erreur: Arguments invalides. Attendu DDMMYYYY et taille_en_cm.
Usage: ./aboutme.sh [ -v ] DDMMYYYY taille_en_cm
  -v  : Affiche un rapport détaillé avec des graphiques sur 24h.
root@pi5:~# ./aboutme.sh 01031978 187
============================
      Human System Monitor
============================
🎂 Uptime : 47 ans, 31 semaines, 6 jours
📏 Taille : 187 cm → 42.07 U

🧠 Charge mentale (CPU Load) : 43 %
🗂️ Capacité cognitive (RAM) : 12997 MB utilisés
🔋 Niveau d'énergie (Battery) : 100 %
🌡️ Température émotionnelle    : 38.2 °C
============================
````

Un mode verbose existe également ! ;)

---- 

[![asciicast](https://asciinema.org/a/OpwoqbAd3a2ZsTPzTJCnDFMC9.svg)](https://asciinema.org/a/OpwoqbAd3a2ZsTPzTJCnDFMC9)

---- 
