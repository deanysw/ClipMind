#!/usr/bin/env bash
# 0.4.0: connect to a network share, remember it, reconnect by itself, scan only scan_dirs.
# No real server: fake `mount` / `gio` / `open` on PATH pretend to mount by creating a folder. Prints PASS lines.
set -uo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; [ -n "${KEEP:-}" ] || trap 'rm -rf "$T"' EXIT
export PATH="${XDG_DATA_HOME:-$HOME/.local/share}/clipmind/bin:$PATH"
export XDG_CONFIG_HOME="$T/conf"; unset CLIPMIND_LIBRARY REELCREW_LIBRARY
C(){ python3 "$here/skills/clipmind/scripts/clipmind.py" "$@"; }
fail(){ echo "FAIL $*"; exit 1; }
expect(){ python3 -c "import json,sys;d=json.load(sys.stdin);assert ($2),json.dumps(d,ensure_ascii=False)[:1200]" || fail "$1"; }
# the "server": a folder that holds the share's content; "mounting" moves it to $T/Volumes/<name>[-N] (a real folder,
# so paths look like a real mount), "unmounting" moves it back
SRV="$T/server/Footage Share"; mkdir -p "$SRV/01 素材/day1" "$SRV/其他/参考" "$T/Volumes" "$T/bin"
TABLE="$T/mounts"; : > "$TABLE"
cat > "$T/bin/mount" <<SH
#!/usr/bin/env bash
cat "$TABLE"
SH
cat > "$T/bin/gio" <<SH
#!/usr/bin/env bash
# gio mount smb://user@host/share  -> link the server folder at the next free mount point
n="$T/Volumes/Footage Share"; i=1; while [ -e "\$n" ]; do n="$T/Volumes/Footage Share-\$i"; i=\$((i+1)); done
mv "$SRV" "\$n"; echo "//editor@nas.local/Footage%20Share on \$n (smbfs, nodev)" >> "$TABLE"
echo "\$2" >> "$T/gio-calls"
SH
cp "$T/bin/gio" "$T/bin/open"; chmod +x "$T/bin/"*
export PATH="$T/bin:$PATH"
mk(){ ffmpeg -v error -f lavfi -i "$2=s=640x360:d=3" -f lavfi -i "$3=s=640x360:d=3" -filter_complex "[0][1]concat=n=2:v=1" -r 30 "$1"; }
mk "$SRV/01 素材/day1/a.mp4" testsrc2 smptebars; mk "$SRV/其他/参考/ref.mp4" rgbtestsrc testsrc

C connect "smb://editor:secret@nas.local/Footage%20Share" | expect "S1 not a library yet" "d['ok'] is False and 'init' in d['next'] and d['just_connected']"
grep -q secret "$T/conf/clipmind/shares.json" && fail "S1 password was saved"
C init "$T/Volumes/Footage Share" >/dev/null
printf '## Lumi\n' > "$T/Volumes/Footage Share/.clipmind/products.md"
C connect "smb://editor@nas.local/Footage%20Share" | expect "S1 connected" "d['ok'] and not d['just_connected'] and d['project']['products']==['Lumi']"
echo "PASS S1 connect mounts the share, keeps no password, remembers the library"

python3 - "$T/Volumes/Footage Share/.clipmind/config.json" <<'PY'
import json,sys;p=sys.argv[1];c=json.load(open(p));c["scan_dirs"]=["01 素材"];json.dump(c,open(p,"w"),ensure_ascii=False)
PY
cd "$T"; C scan | expect "S2 scan_dirs" "d['new_videos']==1 and d['items'][0]['path'].startswith('01 素材/')"
echo "PASS S2 scan_dirs: only the listed subfolder is searched for new footage"

# the share drops: unmount (remove link + table); next command reconnects by itself
mv "$T/Volumes/Footage Share" "$SRV"; : > "$TABLE"; : > "$T/gio-calls"
cd "$T"; C doctor | expect "S3 reconnect" "d.get('shots_total') is not None and d['library'].endswith('Footage Share')"
grep -q "smb://editor@nas.local/Footage%20Share" "$T/gio-calls" || fail "S3 no reconnect call"
echo "PASS S3 library on a dropped share: the next command reconnects with the saved address and carries on"

# reconnect lands on a new mount point (macOS "名字-1"): the library is found there and remembered
mv "$T/Volumes/Footage Share" "$SRV"; : > "$TABLE"; mkdir "$T/Volumes/Footage Share"   # a stale empty folder blocks the old name
C doctor | expect "S4 moved mount" "d['library'].endswith('Footage Share-1')"
C doctor | expect "S4 remembered" "d['library'].endswith('Footage Share-1')"
C connect | expect "S4 list" "d['shares'][0]['connected'] and d['shares'][0]['library_path'].endswith('-1')"
echo "PASS S4 reconnect to a different mount point: library found there and remembered"

C connect "ftp://x" | expect "S5 bad address" "d['ok'] is False and 'smb://' in d['fix']"
echo "PASS S5 unknown address format explains the right form"
echo "share regression: all PASS"
