# AGENTS.md

Guidance for AI agents (and future me) working on this repository.

## What this is

Personal dotfiles for a **Catppuccin Mocha**-themed **CachyOS / Arch Linux** Wayland desktop. The machine has an **NVIDIA GPU** and **dual 4K HDR monitors** (see Hardware below).

Everything is organized for **[GNU Stow](https://www.gnu.org/software/stow/)**. See `README.md` for the full tool stack.

## Layout & Stow rules

- Each top-level directory is a **stow package** that mirrors the target path relative to `$HOME`.
- Almost all packages resolve to `~/.config/<name>`:
  - `nvim/` → `~/.config/nvim`
  - `hyprland/` → `~/.config/hypr` (plus `~/.config/systemd/user/...`)
  - `bin/` → `~/.config/bin` (NOT `~/.local/bin`)
- **Exceptions** (do not nest under a fake `.config`):
  - `xcompose/.XCompose` → `~/.XCompose`
- Activate a package with `stow <package>` (e.g. `stow nvim`). Never hand-copy files into `$HOME`.
- When adding a new top-level package, mirror the `~/.config/<tool>/` structure exactly (create `.config/<tool>/` inside the package).

## Theme: Catppuccin Mocha

- The single source of truth for the Mocha palette in Hypr\* configs is `hyprmocha/.config/hypr/mocha.conf`.
- Other tools carry their **own copy** of the palette (no central include mechanism): `waybar/mocha.css`, `wlogout/mocha.css`, `walker/themes/catppuccin-mocha/style.css`, `yazi/flavors/catppuccin-mocha.yazi/`, `kitty/current-theme.conf`, `btop`.
- If you change a color, update it **consistently across all tools**. The canonical hex values:
  - base `1e1e2e`, mantle `181825`, crust `11111b`
  - text `cdd6f4`, subtext1 `bac2de`, subtext0 `a6adc8`
  - overlay2 `9399b2`, overlay1 `7f849c`, overlay0 `6c7086`
  - surface2 `585b70`, surface1 `45475a`, surface0 `313244`
  - mauve `cba6f7`, blue `89b4fa`, sapphire `74c7ec`, sky `89dceb`, teal `94e2d5`, green `a6e3a1`, yellow `f9e2af`, peach `fab387`, maroon `eba0ac`, red `f38ba8`, pink `f5c2e7`, flamingo `f2cdcd`, rosewater `f5e0dc`, lavender `b4befe`
  - For a full reference see https://github.com/catppuccin/catppuccin

## Hardware & environment (must not break)

- **Monitors:**
  - `DP-1` = MSI MPG321UX OLED, 4K @ 240 Hz, scale 1.5 — the **primary** display.
  - `HDMI-A-1` = Samsung QCQ90S TV, 4K @ 120 Hz, scale 2.
  - Different scales, separate workspace sets: **1–9** on DP-1, **10–12** on HDMI-A-1.
  - X11 reports monitors in connector order, so the TV appears as X11 screen 0. `hyprland.lua` forces `DP-1` back to primary via `xrandr` on startup. Preserve that.
- **GPU:** NVIDIA. `hyprland.lua` sets `GBM_BACKEND=nvidia-drm`, `ELECTRON_OZONE_PLATFORM_HINT=auto`, `__GLX_VENDOR_LIBRARY_NAME=nvidia`, and `SDL_VIDEODRIVER=wayland,x11`. Do not remove these.
- **Audio:** NVIDIA HDMI — `wireplumber/.config/wireplumber/wireplumber.conf.d/50-nvidia-hdmi.conf` keeps both HDMI outputs active simultaneously. `bin/audio-input.sh` is a wofi-based sink switcher.
- **Hyprland is Lua** (`hyprland/.config/hypr/hyprland.lua`, Hyprland 0.57+). There is no `hyprland.conf`. Use the `hl.*` API; keep `.luarc.json` in sync with the Hyprland Lua API if it changes.
- **hypridle is NOT autostarted by Hyprland.** It is managed by the systemd user service `gamepad-watch.service` (part of the `hyprland` package, enabled at `graphical-session.target`). Do not add it to the Hyprland autostart list — that would run two instances and double-fire idle actions.

## Secrets & safety (hard rules)

- **Never commit secrets.** `.gitignore` excludes `*secrets*`, `*.env`, `.env.*`, and `*fish_variables`.
- Fish sources `~/.secrets.fish` if present (`fish/config.fish`); that file lives outside the repo. Do not add a real `.secrets.fish` to the repo.
- `fish_variables` contains `set -U` state (secrets/history) and must not be tracked. If you need to reproduce universal variables, document them in `config.fish` as `set -Ux`/`set -gx` instead.

## Tool-specific notes

- **Fish** (`fish/`): sources CachyOS's config, `fish_vi_key_bindings`, `fzf` and `starship` in interactive mode. Custom `y` function (`functions/y.fish`) changes the shell's cwd when exiting Yazi. Portuguese input relies on `QT_IM_MODULE=compose` + `~/.XCompose`.
- **Neovim** (`nvim/`): lazy.nvim. `init.lua` only requires `core/*` and registers `plugins/*`. Plugin configs live in `lua/plugins/<name>.lua`; keymaps/options/snippets in `lua/core/`. Keep `lazy-lock.json` committed.
- **XCompose** (`xcompose/.XCompose`): `include "%L"` then custom sequences (`' + c` → `ç`, `' + C` → `Ç`). Keep the `include "%L"` line.
- **uwsm** (`uwsm/.config/uwsm/env`): session environment exports (XCURSOR_SIZE, Qt theme, Wayland bits).
- **walker** package includes a `~/.config/systemd/user/elephant.service` alongside the launcher config.

## Conventions

- Commit style is short and lowercase, prefixing the area: `hyprland: ...`, `nvim: ...`, `chore: ...` (see `git log --oneline`).
- Config files are kept human-readable and commented. Match the existing comment style (`--` in Lua, `#` in shell/conf, `//` in JSONC) and language-appropriate indentation (tabs in Hyprland Lua, 4 spaces in Neovim Lua).
- Before touching a tool's config, read its existing file(s) and the README's "Notable Details" section.

## Validation checklist

- **Stow:** `stow -n <package>` (dry-run) to preview symlinks; `stow <package>` to apply; `stow -R <package>` to restow after edits.
- **Shell:** `fish -n ~/.config/fish/config.fish` to syntax-check; `fish -c 'source ~/.config/fish/config.fish'` for a quick load test.
- **Hyprland:** validate Lua with `hyprctl` or reload via keybind; check `hyprctl monitors` matches the monitor config above.
- **Neovim:** `nvim --headless -c 'lua require("lazy").sync()' -c qa` or open nvim and run `:Lazy` to verify plugins load.
- **Waybar/style:** `waybar` logs to stderr on invalid JSON/CSS; restart it after changes.
