#!/usr/bin/env sh
# Runs bin/herdr-terminal against each fixture's snapshot with a stub herdr
# that records every other call, and compares the calls with `expected`.
# Needs only jq. `./tests/run.sh close` runs the fixtures matching "close".

set -u

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

cat >"$TMP/herdr" <<'STUB'
#!/usr/bin/env sh
if [ "$1 $2" = "api snapshot" ]; then
	jq '{result: {snapshot: .snapshot}}' "$FIXTURE"
	exit 0
fi
printf '%s\n' "$*" >>"$CALLS"
[ "$1 $2" = "pane split" ] && printf '%s\n' '{"result":{"pane":{"pane_id":"w1:pNEW"}}}'
exit 0
STUB
chmod +x "$TMP/herdr"

pass=0
fail=0
for fixture in "$ROOT"/tests/fixtures/*.json; do
	case $(basename "$fixture") in *"${1:-}"*) ;; *) continue ;; esac
	: >"$TMP/calls"
	FIXTURE=$fixture CALLS=$TMP/calls HERDR_BIN_PATH=$TMP/herdr sh "$ROOT/bin/herdr-terminal"
	got=$(jq -R . "$TMP/calls" | jq -sc .)
	want=$(jq -c .expected "$fixture")
	if [ "$got" = "$want" ]; then
		pass=$((pass + 1))
		printf 'ok    %s\n' "$(jq -r .name "$fixture")"
	else
		fail=$((fail + 1))
		printf 'FAIL  %s\n  want %s\n  got  %s\n' "$(jq -r .name "$fixture")" "$want" "$got"
	fi
done

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
