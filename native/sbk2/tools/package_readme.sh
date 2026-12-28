#!/bin/sh
# package_readme.sh SAVES FULLSCREEN [ask]: README.txt of a packaged game (package_windows.sh,
# package_linux.sh), to stdout. ask: a release's, which has no data in it (../../setup).
FIRST=
MOVE=
if [ "$3" = ask ]; then
    FIRST="
The first time you start it, it asks for your own ROM of Snowboard Kids 2 (USA) and makes the
game's data from it, in the folder data beside this file (or, where that cannot be written,
in your own folder). The ROM is not needed after that: you can archive it or remove it.

For a new version, unpack it over this folder. Unpacked anywhere else it copies the data and
the saves of the one you played last, so start it once before you delete the old folder.
"
    MOVE="
Deleting that folder deletes them. Where it cannot be written they are in your own folder of
the system, as they were before version 1.5."
fi
cat <<EOF
SNOWBOARD KIDS 2
$FIRST
Every game controller is a player, in the order they are connected; up to four. The
keyboard is player 1 as well, and player 2 while there is no second game controller.

              Game controller       Player 1's keys     Player 2's keys (number pad)
  Stick       left stick            arrow keys          T G F H         (8 5 4 6)
  A           A                     X                   K               (0)
  B           X or B                Z                   J               (.)
  Z           either trigger        Space or C          L               (+)
  START       menu                  Return              P               (*)
  L, R        the bumpers           Q, E                Y, ;            (/ -)
  C up        Y, right stick up     W                   I               (9)
  C down      right stick down      S                   M               (3)
  C left      right stick left      A                   U               (7)
  C right     right stick right     D                   O               (1)

Escape, or View on a game controller, opens the pause menu, and so does START in a race. There
each player's keys and buttons can be changed.

Playing over a local network: START in the title, then NET PLAY, on up to four machines, each with
its own screen. One is the host, the others join. The system may ask once whether the game may use
the network; Windows' firewall has to let the host's machine through.

Full screen: $2. The game stands still while its window is in the background,
except in a game over the network.

Saves and settings are in $1:
  snowboardkids2.eep               the saved games, as the cartridge holds them
  controller-pak-1.mpk to -4.mpk   each player's Controller Pak, as a real one holds it
  keys.cfg                         the keys and buttons, as the pause menu has set them; delete it
                                   to have the first ones again$MOVE
EOF
