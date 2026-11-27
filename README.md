# My Dotfiles

My terminal setup on macOS: **Neovim** (LazyVim) inside **tmux** in **Ghostty**, with a **zsh** prompt from roundy, with Neovim and tmux themed from the same terminal palette. The older Arch Linux desktop configs (i3, Polybar, Rofi, picom, kitty) live here too.

![Neovim and tmux](screenshots/nvim-tmux.png)

![Neovim dashboard](screenshots/dashboard.png)

## Install

```bash
git clone https://github.com/amarzbar/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh            # symlinks each folder into ~/.config, and zsh/zshrc to ~/.zshrc
```

On macOS:

```bash
brew install neovim tmux ripgrep fd go node fastfetch
brew install --cask ghostty
```

Use a [Nerd Font](https://www.nerdfonts.com/) in your terminal so the icons render. On the first start, Neovim installs its plugins, and Mason installs the language servers.

## Neovim

`nvim/` is a [LazyVim](https://www.lazyvim.org/) config.

- **Languages:** the Go and TypeScript extras plus ESLint (`lazyvim.json`). This gives `gopls` (with staticcheck), golangci-lint, `vtsls` and the ESLint language server, all installed by Mason.
- **Theme** (`lua/plugins/colorscheme.lua`): tokyonight with a transparent background, recoloured from the terminal's palette. It reads `~/.config/kitty/current-theme.conf` at startup and falls back to Cherry Midnight.
- **Statusline:** lualine styled like the tmux bar, with transparent background, coloured text and muted `│` dividers. The mode name changes colour by mode.
- **Diagnostics** (`lua/plugins/lsp.lua`): the full message shows under the cursor's line, wrapped to the window width, instead of being cut off at the end of the line.
- **Dashboard:** a square Kufic header.
- **Notes autosave** (`lua/config/autocmds.lua`): an unnamed buffer is saved as `<cwd>/YYYY-MM-DD.md` the first time you leave insert mode, then autosaves.
- **Terminal keys:** `<C-v>` goes from terminal mode to visual mode, and `<C-x>` goes to normal mode.

## tmux

`tmux/tmux.conf`

| Key | Action |
|---|---|
| `C-Space` | prefix |
| `prefix \|` / `prefix -` | split side by side / top and bottom (keeps the current directory) |
| `prefix h j k l` | move between panes |
| `prefix H J K L` | resize the pane |
| `prefix v` | copy mode: `v` selects, `V` selects a line, `C-v` selects a block, `y` copies to the clipboard |
| `prefix r` | reload the config |

The status bar sits at the top. It uses only ANSI colour indices, so it follows whatever theme the terminal uses, and the background stays transparent. Mouse support is on, windows are numbered from 1, and Esc is fast for Neovim.

## Ghostty

`ghostty/config` is the macOS terminal config:

- **Look:** JetBrains Mono at 13 pt with 10% extra line height, the Catppuccin Mocha theme, 95% opacity with background blur, and a transparent titlebar. A Rosé Pine theme is also in `ghostty/themes/`.
- **No tabs:** the tab bar is hidden and every tab shortcut is unbound, because tmux handles windows.
- **Keys:** `cmd+d` and `cmd+shift+d` split the window, `cmd+alt+←/→` moves between splits, `cmd+enter` toggles fullscreen and `cmd+shift+,` reloads the config.
- **Other settings:** copy on select, Option works as Alt, and shell integration is on.

## Arch Linux (i3)

![i3 desktop](Screenshot.png)

| Config | Path |
|---|---|
| i3 | `i3/config` |
| Polybar | `polybar/` |
| Rofi | `rofi/` |
| picom | `picom/picom.conf` |
| kitty | `kitty/kitty.conf` |

```bash
sudo pacman -S i3 rofi polybar picom kitty feh neovim tmux
i3-msg restart
```

### Wallpaper

At i3 startup, `feh` sets the wallpaper (see `i3/config`):

```
exec --no-startup-id feh --randomize --bg-fill $HOME/Pictures/Wallpapers/
```

`feh` picks a random image from `~/Pictures/Wallpapers/` and paints it as the X root background. To add images to the rotation, put them in that folder.

## zsh

`zsh/zshrc` is linked to `~/.zshrc`. It uses Oh My Zsh with the [roundy](https://github.com/nullxception/roundy) prompt theme: the exit status and user on the left, and the folder and git branch on the right, drawn as rounded pills. The git branch loads in the background, so the prompt stays fast.

- **Install:** `install.sh` installs Oh My Zsh if it's missing and clones roundy into `~/.oh-my-zsh/custom/themes/roundy`. Update roundy with `git -C ~/.oh-my-zsh/custom/themes/roundy pull`.
- **Options:** set `ROUNDY_*` variables above `source $ZSH/oh-my-zsh.sh`, for example `ROUNDY_DIR_MODE="short"` or `ROUNDY_PROMPT_HAS_GAP=false`.
- **tmux:** a new Ghostty window starts tmux automatically.
- **Private settings:** hosts, IPs and tokens go in `~/.zshrc.local`, which `zshrc` sources and the repo doesn't track.

## fastfetch

`fastfetch/config.jsonc` shows the na'layn (from `Nalayn.af`) as a real image next to the system info. `nalayn.png` is the artwork with its background removed.

- The image is drawn by `kitten icat` (kitty graphics protocol), so it needs Ghostty or another terminal that supports that protocol, and `kitten` on your PATH. Get `kitten` from the [kitty releases](https://github.com/kovidgoyal/kitty/releases) (`kitten-darwin-arm64`, saved as `~/.local/bin/kitten`).
- Inside tmux, `kitten icat` uses unicode placeholders, so tmux treats the image like text: it scrolls with the output and goes away when you switch panes or windows. This also needs `allow-passthrough on`, which `tmux.conf` sets.
- Change the size with `"height"` in the `logo` block. The aspect ratio is kept.

`neofetch/` holds the older neofetch config with the Salik ASCII logo.

