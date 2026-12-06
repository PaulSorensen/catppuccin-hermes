# Catppuccin Hermes

[![Badge](https://img.shields.io/badge/License-MIT-97CA00)](/LICENSE)
[![Badge](https://img.shields.io/badge/Bash-4.0%2B-007ee7?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Badge](https://img.shields.io/badge/-Buy%20Me%20a%20Coffee-dab728?logo=buymeacoffee&logoColor=white)](https://buymeacoffee.com/paulsorensen)

The Catppuccin Hermes color theme (inspired by Hermes Desktop Catppuccin theme) for:

- **KDE Plasma** — window/UI color scheme + custom accent color
- **Konsole** — terminal profile + color scheme
- **Sublime Text** — UI theme + syntax color scheme
- **Starship** — prompt colors (directory, prompt character, command duration, Python version)
- **Tabby** — terminal color scheme (same palette as Konsole) + custom CSS for the UI colors

## Screenshot

[![Catppuccin Hermes screenshot](assets/screenshot.png)](assets/screenshot.png)

## Install

    ./install.sh

This **installs the theme, or updates it if it's already installed** — running it
again just re-applies the current files. The theme is set as the active one in every
app, so there's nothing to select manually. Apps that aren't installed are skipped.

After running, restart Sublime/Tabby/Konsole and open a new shell (Starship) to see the changes.

**Starship:** only the settings in `starship/starship.toml` are set in
`~/.config/starship.toml` (replaced, or added if missing); the rest of your prompt
config is kept.

**Tabby:** close Tabby before running. Only the Catppuccin Hermes color scheme, the
active color scheme and the custom CSS in `~/.config/tabby/config.yaml` are changed;
everything else, including your other custom color schemes, is kept (backup:
`config.yaml.bak`).

Terminal programs that draw their own fixed colors (e.g. Claude Code's message and
menu highlight backgrounds) aren't affected by the Konsole/Tabby color schemes.

## Layout

    kde/         KDE color scheme
    konsole/     Konsole profile + color scheme
    sublime/     Sublime UI theme (tabs, find panel buttons) + color scheme
    starship/    Starship settings merged into your starship.toml
    tabby/       Tabby color scheme + custom CSS (mauve accent, tabs, settings, selectors, badges)
    hermes/      colors.ini — the full reference palette (for porting to new apps)
    wallpapers/  Custom wallpapers matching Catppuccin Hermes. Set manually

## Updating the colors

Edit the files in the app folders, then re-run `./install.sh`. To build a theme for
a new app, use `hermes/colors.ini` as the source of truth.

## Built & tested on

| | Version |
|---|---|
| Fedora Linux | 45 |
| KDE Plasma | 6.8.4 |
| Konsole | 26.08.3 |
| Sublime Text | Build 4215 |
| Starship | 1.24.2 |
| Tabby | 1.0.223 |
| Bash | 5.3 (4.0+ required) |

## Extras

Other resources that match Catppuccin Hermes but aren't installed by `install.sh`:

- **Firefox** — [Catppuccin Mocha (no borders)](https://addons.mozilla.org/en-US/firefox/addon/catppuccin-mocha-no-borders/) theme for Firefox

- **Obsidian** — [Catppuccin](https://github.com/catppuccin/obsidian) theme for Obsidian

## Author

**Paul Sørensen**  

- Website: [https://paulsorensen.io](https://paulsorensen.io)  
- GitHub: [https://github.com/paulsorensen](https://github.com/paulsorensen)

## License

This project is licensed under the MIT License.  
See [LICENSE](LICENSE) for details.