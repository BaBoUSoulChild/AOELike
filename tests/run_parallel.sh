#!/bin/bash
# Lance chaque fichier de test dans son propre Godot, plusieurs à la fois.
# Les tests attendent surtout que le temps du jeu passe (un villageois qui
# marche, un arbre qu'on coupe) : en parallèle, la batterie va 4 à 5 fois
# plus vite qu'en un seul Godot.
#
# usage : tests/run_parallel.sh [arguments Godot en plus, ex. --max-fps 20]
# variables : GODOT (défaut : godot), JOBS (défaut : 6)
set -u
GODOT=${GODOT:-godot}
JOBS=${JOBS:-6}
EXTRA="$*"
cd "$(dirname "$0")/.."
OUT=$(mktemp -d)
ls tests/test_*.gd | xargs -n1 basename | xargs -P "$JOBS" -I{} sh -c \
	"timeout 600 $GODOT --headless $EXTRA res://tests/run_tests.tscn -- --only={} > $OUT/{}.log 2>&1; echo \$? > $OUT/{}.code"
status=0
total=0
for f in tests/test_*.gd; do
	name=$(basename "$f")
	code=$(cat "$OUT/$name.code" 2>/dev/null || echo 1)
	bilan=$(grep -h "BILAN" "$OUT/$name.log" 2>/dev/null)
	# lire un objet effacé : un simple message ici, mais le jeu en ligne se fige
	freed=$(grep -c "previously freed" "$OUT/$name.log" 2>/dev/null)
	if [ "${freed:-0}" != "0" ]; then
		echo "FAIL $name lit un objet effacé ($freed fois)"
	fi
	if [ "$code" != "0" ] || [ -z "$bilan" ] || [ "${freed:-0}" != "0" ]; then
		status=1
		echo "::group::ÉCHEC $name (code $code)"
		cat "$OUT/$name.log"
		echo "::endgroup::"
	fi
	n=$(echo "$bilan" | awk '{print $5}')
	total=$((total + ${n:-0}))
done
echo "$(ls tests/test_*.gd | wc -l) fichiers, $total vérifications réussies"
grep -h "FAIL\|SCRIPT ERROR" "$OUT"/*.log
rm -rf "$OUT"
exit $status
