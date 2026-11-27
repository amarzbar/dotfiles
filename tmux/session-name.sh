#!/usr/bin/env bash
# Prints a random Islamic virtue / concept not already used by a tmux session.
names=(sabr shukr istiqama tawakkul ihsan ikhlas taqwa tawbah rida yaqin
       khushu zuhd wara haya adab dhikr muraqaba mahabba khawf raja
       tawadu qanaah sidq amanah rahmah hilm karam niyyah himmah ihtisab)
used=" $(tmux list-sessions -F '#S' 2>/dev/null | tr '\n' ' ') "
free=()
for n in "${names[@]}"; do [[ $used == *" $n "* ]] || free+=("$n"); done
if (( ${#free[@]} )); then
  echo "${free[RANDOM % ${#free[@]}]}"
else
  n=${names[RANDOM % ${#names[@]}]}; i=2
  while [[ $used == *" $n-$i "* ]]; do ((i++)); done
  echo "$n-$i"
fi
