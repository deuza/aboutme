# aboutme
A very simple and useless (therefore indispensable !) shell script about you !
Put it in your .bash_profile and enjoy !

---- 

root@pi5:~# ./aboutme.sh
Erreur: Arguments invalides. Attendu DDMMYYYY et taille_en_cm.
Usage: ./aboutme.sh [ -v ] DDMMYYYY taille_en_cm
  -v  : Affiche un rapport détaillé avec des graphiques sur 24h.
root@pi5:~#

---- 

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
root@pi5:~#

---- 

root@pi5:~# ./aboutme.sh -v 01031978 187
============================
      Human System Monitor
============================
🎂 Uptime : 47 ans, 31 semaines, 6 jours
📏 Taille : 187 cm → 42.07 U

 📊 Charge mentale (CPU) - 24h
100 │
 90 │
 80 │
 70 │
 60 │                      █   █ █   █       █
 50 │        █     █ █ █ █ █ █ █ █ █ █ █ █ █ █   █ █
 40 │    █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
 30 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
 20 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
 10 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
  0 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
    └────────────────────────────────────────────────
      0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23


 ⚡ Niveau d'énergie (Battery) - 24h
100 │█ █ █ █
 90 │█ █ █ █ █     █
 80 │█ █ █ █ █ █ █ █
 70 │█ █ █ █ █ █ █ █ █ █ █
 60 │█ █ █ █ █ █ █ █ █ █ █ █ █
 50 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
 40 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
 30 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
 20 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
 10 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
  0 │█ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █ █
    └────────────────────────────────────────────────
      0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23


--- Snapshot Metrics (Current) ---
🗂️ Capacité cognitive (RAM) : 10818 MB utilisés
🌡️ Température émotionnelle    : 37.8 °C
============================
root@pi5:~#

---- 

[![asciicast](https://asciinema.org/a/OpwoqbAd3a2ZsTPzTJCnDFMC9.svg)](https://asciinema.org/a/OpwoqbAd3a2ZsTPzTJCnDFMC9)

---- 
