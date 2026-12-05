#!/usr/bin/env bash
# Installs/updates the Catppuccin themes for KDE Plasma 6, Konsole, Sublime Text, Starship and Tabby.
# Re-run any time after editing the files in this folder — every run re-applies them.
# Apps that aren't installed are skipped.
#
#  - KDE, Konsole & Sublime: theme files are copied (overwrites a previous install)
#    and set as the active theme/profile.
#  - Starship: only the keys in starship/starship.toml are set in ~/.config/starship.toml
#    (replaced or inserted); the rest of the file is kept.
#  - Tabby: config.yaml is NEVER replaced — only these color settings are
#    rewritten in place (keys are created if missing):
#      terminal.customColorSchemes — only the Catppuccin Hermes entry (others kept)
#      terminal.colorScheme        — sets Catppuccin Hermes as the active scheme
#      appearance.css              — custom CSS
#    SSH profiles, known hosts, hotkeys, etc. are untouched. Close Tabby before running.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# each app is only themed if it's installed; otherwise it's skipped
has() { command -v "$1" >/dev/null 2>&1; }
skip() { printf '%-8s not installed — skipped\n' "$1:"; }

# KDE Plasma 6 ----------------------------------------------------------------
if has plasmashell; then
  install -Dm644 "$DIR/kde/Catppuccin Hermes.colors" \
    "$HOME/.local/share/color-schemes/Catppuccin Hermes.colors"
  # custom accent color (colors.ini: ui_dark.kdeAccent) — System Settings > Colors &
  # Themes > Accent color. Plasma applies it on top of the scheme's highlight/focus colors.
  KDE_ACCENT="#a2a1bd"
  KDE_ACCENT_RGB="$(printf '%d,%d,%d' "0x${KDE_ACCENT:1:2}" "0x${KDE_ACCENT:3:2}" "0x${KDE_ACCENT:5:2}")"
  # set as the active color scheme + accent; drop the stale hash so Plasma recomputes it
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group General --key ColorScheme "Catppuccin Hermes"
    kwriteconfig6 --file kdeglobals --group General --key AccentColor "$KDE_ACCENT_RGB"
    kwriteconfig6 --file kdeglobals --group General --key LastUsedCustomAccentColor "$KDE_ACCENT_RGB"
    kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper false
    sed -i '/^ColorSchemeHash=/d' "$HOME/.config/kdeglobals"
  else
    echo "KDE:     WARNING: kwriteconfig6 not found — pick the scheme + accent manually" >&2
  fi
  # tell the running session to re-apply colors (without this, apps keep the old
  # palette until you toggle schemes in System Settings). Clearing the key first
  # forces plasma-apply-colorscheme to actually re-notify instead of bailing out
  # with "already set" when the file was written above. The scheme is applied with
  # the AccentColor written above. Don't pass --accent-color here: with it, only the
  # accent is applied and the (just cleared) scheme is not.
  if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    kwriteconfig6 --file kdeglobals --group General --key ColorScheme "" 2>/dev/null
    plasma-apply-colorscheme "Catppuccin Hermes" || true
  fi
  echo "KDE:     'Catppuccin Hermes' installed and applied (accent $KDE_ACCENT)"
else
  skip KDE
fi

# Konsole ----------------------------------------------------------------
if has konsole; then
  KONSOLE=~/.local/share/konsole
  install -Dm644 "$DIR/konsole/Catppuccin Hermes.colorscheme" \
    "$KONSOLE/Catppuccin Hermes.colorscheme"
  install -Dm644 "$DIR/konsole/Catppuccin Hermes.profile" \
    "$KONSOLE/Catppuccin Hermes.profile"
  # set as default profile (creates the [Desktop Entry] section if missing)
  KRC="$HOME/.config/konsolerc"
  [ -f "$KRC" ] || touch "$KRC"
  if grep -q '^DefaultProfile=' "$KRC"; then
    sed -i 's|^DefaultProfile=.*|DefaultProfile=Catppuccin Hermes.profile|' "$KRC"
  elif grep -q '^\[Desktop Entry\]' "$KRC"; then
    sed -i '/^\[Desktop Entry\]/a DefaultProfile=Catppuccin Hermes.profile' "$KRC"
  else
    printf '\n[Desktop Entry]\nDefaultProfile=Catppuccin Hermes.profile\n' >> "$KRC"
  fi
  echo "Konsole: profile 'Catppuccin Hermes' installed and set as default"
else
  skip Konsole
fi

# Sublime Text ----------------------------------------------------------------
if has subl || [ -d /opt/sublime_text ]; then
  SUBLIME_USER="$HOME/.config/sublime-text/Packages/User"
  install -Dm644 "$DIR/sublime/Catppuccin Hermes.sublime-color-scheme" \
    "$SUBLIME_USER/Catppuccin Hermes.sublime-color-scheme"
  install -Dm644 "$DIR/sublime/Catppuccin Hermes.sublime-theme" \
    "$SUBLIME_USER/Catppuccin Hermes.sublime-theme"
  # set theme + color scheme in Preferences.sublime-settings (keys replaced, rest kept)
  PREFS="$SUBLIME_USER/Preferences.sublime-settings"
  [ -f "$PREFS" ] || printf '{\n}\n' > "$PREFS"
  python3 - "$PREFS" <<'PYEOF'
import re, sys
p = sys.argv[1]
s = open(p).read()
for key, val in [("theme", "Catppuccin Hermes.sublime-theme"),
                 ("color_scheme", "Packages/User/Catppuccin Hermes.sublime-color-scheme")]:
    pat = re.compile(r'"%s"\s*:\s*"[^"]*"' % key)
    if pat.search(s):
        s = pat.sub(lambda m: '"%s": "%s"' % (key, val), s, count=1)
    else:   # append before the closing brace (comma only if there are other keys)
        head = s.rstrip().rstrip("}").rstrip().rstrip(",")
        s = head + ("" if head.endswith("{") else ",") + '\n\t"%s": "%s"\n}' % (key, val)
open(p, "w").write(s)
PYEOF
  echo "Sublime: theme + color scheme installed and set active"
else
  skip Sublime
fi

# Starship ----------------------------------------------------------------
# merge our keys (starship/starship.toml) into ~/.config/starship.toml: each key is
# replaced in its [table], or inserted (creating the table if needed); the rest of the
# user's config is kept
if has starship; then
  STARSHIP_TOML="${STARSHIP_CONFIG:-$HOME/.config/starship.toml}"
  mkdir -p "$(dirname "$STARSHIP_TOML")"
  [ -f "$STARSHIP_TOML" ] || : > "$STARSHIP_TOML"
  python3 - "$DIR/starship/starship.toml" "$STARSHIP_TOML" <<'PYEOF'
import re, sys
src, dst = sys.argv[1], sys.argv[2]
header = re.compile(r"^\s*\[([^\[\]]+)\]\s*(#.*)?$")
keyline = re.compile(r"^\s*([A-Za-z0-9_-]+)\s*=")

# our settings: {table: [(key, "key = value" line), ...]}
ours, table = {}, ""
for line in open(src, encoding="utf-8").read().splitlines():
    m = header.match(line)
    if m: table = m.group(1).strip(); ours.setdefault(table, []); continue
    k = keyline.match(line)
    if k and not line.lstrip().startswith("#"): ours.setdefault(table, []).append((k.group(1), line.strip()))

lines = open(dst, encoding="utf-8").read().splitlines()
for table, items in ours.items():
    # locate the table's line range [start, end)
    start = next((i for i, l in enumerate(lines) if (m := header.match(l)) and m.group(1).strip() == table), None)
    if start is None:
        while lines and not lines[-1].strip(): lines.pop()
        lines += ([""] if lines else []) + ["[%s]" % table] + [l for _, l in items]
        continue
    end = next((i for i in range(start + 1, len(lines)) if header.match(lines[i])), len(lines))
    insert_at = start + 1
    for key, newline in items:
        hit = next((i for i in range(start + 1, end) if (k := keyline.match(lines[i])) and k.group(1) == key), None)
        if hit is not None:
            lines[hit] = newline
        else:
            lines.insert(insert_at, newline); end += 1
        insert_at = (hit if hit is not None else insert_at) + 1
open(dst, "w", encoding="utf-8").write("\n".join(lines) + "\n")
PYEOF
  echo "Starship: settings merged into $STARSHIP_TOML — open a new shell"
else
  skip Starship
fi

# Tabby ----------------------------------------------------------------
# replace_block <file> <2-space-key> <snippet> [block-must-contain] [value-suffix]
# Finds "  key:" (any style: block, folded, flow — inline values dropped too),
# skips its whole body, and replaces it with "  key:<suffix>" + snippet lines.
# With [block-must-contain], the existing block is kept unless it holds that text.
replace_block() {
  awk -v key="$2" -v snip="$3" -v req="${4:-}" -v style="${5:-}" '
    function emit(  line) {
      print "  " key ":" style
      while ((getline line < snip) > 0) print line
      close(snip)
    }
    BEGIN { s = 0; done = 0 }
    s == 0 && $0 ~ "^  " key ":" { s = 1; buf = ""; next }
    s == 1 {
      if ($0 ~ /^[^[:space:]]/ || $0 ~ /^  [^[:space:]]/) {   # next 2-space or top-level key
        if (!done && (req == "" || index(buf, req) > 0)) { emit(); done = 1 }
        else printf "%s", buf
        s = 0; print; next
      }
      buf = buf $0 "\n"; next
    }
    { print }
    END { if (s == 1) { if (!done && (req == "" || index(buf, req) > 0)) emit(); else printf "%s", buf } }
  ' "$1"
}

# merge_scheme <file> <snippet>
# Inside "  customColorSchemes:", replaces only the list item whose name is
# "Catppuccin Hermes" (or appends it) — other custom schemes are kept.
merge_scheme() {
  awk -v snip="$2" '
    function flush_item() {
      if (item != "" && item !~ /name: *["\x27]?Catppuccin Hermes["\x27]? *\n/) printf "%s", item
      item = ""
    }
    function finish(  line, d) {
      flush_item()
      d = (ind == "") ? 0 : length(ind) - 6      # re-indent our "    - " item to match the list
      while ((getline line < snip) > 0) {
        if (d < 0) line = substr(line, 1 - d)
        else if (d > 0) line = sprintf("%" d "s", "") line
        print line
      }
      close(snip); s = 2
    }
    s == 0 && /^  customColorSchemes:/ { print "  customColorSchemes:"; s = 1; next }
    s == 1 {
      if ($0 ~ /^[^[:space:]]/ || $0 ~ /^  [^[:space:]-]/) { finish(); print; next }  # block ended
      if ($0 ~ /^ *#/) next                                                        # drop full-line comments
      if (ind == "" && match($0, /^ *- /)) ind = substr($0, 1, RLENGTH)             # item indent
      if (ind != "" && index($0, ind) == 1) flush_item()                            # next item
      item = item $0 "\n"; next
    }
    { print }
    END { if (s == 1) finish() }
  ' "$1"
}

# ensure_key <file> <top-level-section> <2-space-key>
# Adds an empty "  key: ''" under "section:" if the key is missing (Tabby only writes
# keys that differ from its defaults), so replace_block can fill it afterwards.
# Handles "section:" with children, "section: {}" and a missing section.
ensure_key() {
  grep -q "^  $3:" "$1" && return 0
  if grep -q "^$2: *{} *\$" "$1"; then
    sed -i "s/^$2: *{} *\$/$2:\n  $3: ''/" "$1"
  elif grep -q "^$2: *\$" "$1"; then
    sed -i "/^$2: *\$/a\\  $3: ''" "$1"
  elif ! grep -q "^$2:" "$1"; then
    printf "%s:\n  %s: ''\n" "$2" "$3" >> "$1"
  fi
  grep -q "^  $3:" "$1" \
    || echo "Tabby:   WARNING: couldn't add $2.$3 to config.yaml — not applied." >&2
}

if has tabby || [ -d /opt/Tabby ]; then
  TABBY_CONFIG="$HOME/.config/tabby/config.yaml"
  if [ -f "$TABBY_CONFIG" ]; then
    # dropdown entry: list item kept as-is (4-space "- name:"), merged into the list
    sed '/^ *#/d' "$DIR/tabby/catppuccin-hermes.yaml" > "$TMP/custom"
    # active scheme: same colors as a mapping under "  colorScheme:"
    # (drop comments, turn "- name:" into "name:", dedent the rest of the body)
    sed -e '/^ *#/d' -e 's/^    - name:/    name:/;t' -e 's/^  //' \
        "$DIR/tabby/catppuccin-hermes.yaml" > "$TMP/active"
    # custom CSS: our CSS file indented as a literal block scalar body
    sed 's/^/    /' "$DIR/tabby/custom-css.css" > "$TMP/css"

    cp "$TABBY_CONFIG" "$TABBY_CONFIG.bak"
    ensure_key "$TABBY_CONFIG" terminal customColorSchemes
    ensure_key "$TABBY_CONFIG" terminal colorScheme
    ensure_key "$TABBY_CONFIG" appearance css
    merge_scheme "$TABBY_CONFIG" "$TMP/custom" \
      | replace_block /dev/stdin colorScheme "$TMP/active" \
      | replace_block /dev/stdin css "$TMP/css" "" " |-" \
      > "$TABBY_CONFIG.tmp"
    mv "$TABBY_CONFIG.tmp" "$TABBY_CONFIG"
    echo "Tabby:   'Catppuccin Hermes' installed and set active (backup: config.yaml.bak) — restart Tabby"
  else
    echo "Tabby:   config not found at $TABBY_CONFIG — open Tabby once, close it, and re-run"
  fi
else
  skip Tabby
fi
