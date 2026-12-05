# Catppuccin Hermes — project notes

Theme pack for Fedora KDE: KDE Plasma, Konsole, Sublime Text, Starship, Tabby. `install.sh`
copies/merges the files from the app folders and sets each theme active; apps that
aren't installed are skipped. `hermes/colors.ini` is the reference palette for new apps.
See README.md for layout and usage.

## Working with the owner

- Apply changes on the real system right away (run the relevant installer step) and
  verify; don't ask for confirmation on routine steps.
- Don't add behavior to `install.sh` that wasn't asked for (e.g. one-off cleanup of
  the owner's own config belongs on the PC, not in the script).
- Visual tweaks are iterative: the owner sends screenshots, picks colors. Sample
  screenshot pixels with PIL to get exact hexes instead of guessing.
- Keep README.md, the header comment in install.sh and colors.ini comments in sync
  after changes.

## Palette decisions (beyond upstream Catppuccin Mocha)

- `background` #1e1e2a — KDE window/view/titlebar.
- `backgroundDark` #20202a — Sublime editor + active tab, Konsole/Tabby terminal bg,
  and ANSI black/bright black (= bg, intentional).
- `tabBar` #121218 — Sublime tab bar + inactive tabs (copied from Tabby's tab bar).
- Accent is mauve #cba6f7 everywhere; dark text on mauve is #1e1e2e; secondary/inactive
  text is subtext0 #a6adc8; normal text #cdd6f4.
- Konsole/Tabby ANSI "red" is mauve (#81699e, bright #c8a3f4) — Tabby copies the
  Konsole palette exactly.

## KDE Plasma (6.8.4)

- Custom accent #a2a1bd (`kdeAccent` in colors.ini): kdeglobals [General]
  `AccentColor` + `LastUsedCustomAccentColor` (r,g,b) + `accentColorFromWallpaper=false`.
  Plasma derives Selection/focus/link colors from it when the scheme is applied.
- Trap: `plasma-apply-colorscheme --accent-color X "Scheme"` applies ONLY the accent,
  not the scheme. Since install.sh clears `ColorScheme` first (to force a re-apply),
  that left kdeglobals with no scheme colors. Write AccentColor with kwriteconfig6,
  then run `plasma-apply-colorscheme "Catppuccin Hermes"` without -a.

## Tabby (1.0.223) — how its colors work

- With the default theme "Follow the color scheme", `tabby-core/src/services/themes.service.ts`
  derives all UI CSS variables from the *terminal* color scheme: colors[4] = primary/accent,
  colors[1] = danger, colors[3] = warning, colors[8] = link buttons, foreground darkened
  25%/50% = `--theme-fg-more` / `--theme-fg-more-2` (comes out blue for #cdd6f4).
  So UI fixes need custom CSS; changing ANSI slots would wreck terminal colors.
- Variables are set inline on `<html>` → overrides need `!important`. The theme
  stylesheet is appended after `style#custom-css`, so same-specificity rules also need
  `!important`.
- Useful sources (raw GitHub, tag v1.0.223): `tabby-core/src/theme.new.scss`,
  `tabby-core/src/components/*.pug`, `tabby-terminal/src/components/*.pug`.
- Selectors that work: `tab-header:not(.active)` (inactive tab text), `.nav`
  (`--bs-nav-link-color`), `.list-group-item.active` (selected rows), `.badge.text-bg-*`,
  `.btn-link` (`--bs-btn-*`), `.form-control:focus` (focus ring is a box-shadow).
- `install.sh` edits `~/.config/tabby/config.yaml` in place with awk (no YAML lib):
  ensure_key creates missing keys, merge_scheme replaces only the "Catppuccin Hermes"
  entry in customColorSchemes, replace_block sets colorScheme + appearance.css.
  Tabby must be closed (it rewrites the config on exit). Tabby writes list items at a
  4-space indent ("    - ").

## Sublime Text (Build 4215) — Adaptive theme traps

- Our theme extends `Adaptive.sublime-theme` (inside
  `/opt/sublime_text/Packages/Theme - Default.sublime-package`, a zip — unzip it to read rules).
- Tab attribute for the open tab is `selected` (there is no `active`).
- Tab shape is layer1, tinted with the editor bg via `tint_index: 1` and hidden on
  unselected tabs; layer0 is only the corner cut-outs. To recolor the selected tab set
  `tint_index: -1` + `layer1.tint`.
- Buttons (`button_control`) are a white texture at ~15% opacity → set tint + opacity 1.
- Color scheme global `accent` colors selected find-toggle icons (set to mauve).
- Active-tab top border: layer2 of tab_control is Adaptive's built-in
  `tab_rounded_highlight.png` (thin line along the rounded top edge, all scales),
  hidden by default — tint + opacity 1 on `selected`. No custom texture needed.
  (Also used for dirty tabs only if `highlight_modified_tabs` is on.)
- Tried and rejected by owner for tabs: mauve pill, dark active tab, #1e1e23 inactive.

## Starship

- `starship/starship.toml` holds only our keys ([directory] style, [cmd_duration] style, [character]
  success/error symbol). install.sh merges them into ~/.config/starship.toml
  (or $STARSHIP_CONFIG) with a small Python line-based merge — replace key in its
  table, else insert, else append the table. Owner rejected overwriting the whole file.

## Konsole / Claude Code

- Claude Code's grey user-message background and menu highlight (#373737) are drawn by
  Claude Code itself, not the terminal palette. Owner chose to leave them.
  (Possible later: custom theme in `~/.claude/themes/<slug>.json`, token
  `userMessageBackground`.)

## Testing install.sh safely

- Run only the Tabby part against a fake HOME:
  `(echo 'set -euo pipefail; DIR=<repo>; TMP=$(mktemp -d)'; sed -n '/^# Tabby ---/,$p' install.sh) > t.sh`
  then `HOME=<scratch> bash t.sh`; check with `python3 -c 'import yaml; ...'`.
- Test "not installed" by running with `PATH` pointing to a dir of symlinks
  (`type -P`, not `command -v`) to only the needed tools, and the `/opt/...` checks
  rewritten to nonexistent paths.

## Ideas / open items

- Flatpak installs aren't detected by install.sh.
- Extras section in README lists external resources (Firefox add-on).
