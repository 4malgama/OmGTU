#!/bin/bash
printf '\e[35m'
/usr/games/cowsay -f dragon < "$HOME/remember.it"
status=$?
printf '\e[0m'
exit "$status"
