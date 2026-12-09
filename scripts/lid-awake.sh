#!/bin/sh
# Tiene il Mac sveglio a coperchio chiuso per un tempo dato, poi rimette lo stop.
# Uso: lid-awake.sh 3h | 90m      (chiede la password: pmset -a disablesleep richiede root)
# Si ferma e ripristina prima se: Ctrl-C/chiusura del terminale, niente alimentatore, batteria < 20%,
# avviso termico di macOS. Solo comandi nativi (pmset). Test senza root: SET=echo lid-awake.sh 2m
SET=${SET:-pmset}
case $1 in
  *h) secs=$(( ${1%h} * 3600 )) ;;
  *m) secs=$(( ${1%m} * 60 )) ;;
  *) echo "uso: $0 <ore>h | <minuti>m   (es. 3h, 90m)" >&2; exit 1 ;;
esac
[ "$secs" -gt 0 ] || { echo "durata non valida: $1" >&2; exit 1; }
[ "$SET" = pmset ] && [ "$(id -u)" != 0 ] && exec sudo "$0" "$@"

restore() { $SET -a disablesleep 0; echo "lid-awake: stop ripristinato ($1)"; exit 0; }
trap 'restore interrotto' INT TERM HUP

$SET -a disablesleep 1
end=$(( $(date +%s) + secs ))
echo "lid-awake: attivo fino alle $(date -r "$end" +%H:%M). Ctrl-C per fermare prima."
while [ "$(date +%s)" -lt "$end" ]; do
  batt=$(pmset -g batt)
  echo "$batt" | grep -q "AC Power" || restore "alimentatore scollegato"
  pct=$(echo "$batt" | grep -o '[0-9]*%' | tr -d %)
  [ "${pct:-100}" -ge 20 ] || restore "batteria al $pct%"
  pmset -g therm | grep -q 'warning level set' && restore "avviso termico"
  sleep 60
done
restore "tempo scaduto"
