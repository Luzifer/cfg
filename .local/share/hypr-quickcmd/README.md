# hypr-quickcmd

A Rofi command prompt for Hyprland. Open it from a terminal or a keybinding to switch to a named workspace, move the focused window, or resize it.

## Requirements

- Node.js 26 or newer
- `rofi` and `hyprctl` on your `PATH`
- A running Hyprland session with support for Lua dispatchers (`hl.dsp`) via `hyprctl dispatch`

## Usage

From the project directory, run:

```sh
node main.ts
```

The script runs directly from TypeScript and needs no build or package installation.

Type a command in the Rofi prompt and press Enter. Press Esc to cancel.

| Command | Example | Effect |
| --- | --- | --- |
| `ws <name>` | `ws work` | Switch to the named workspace, creating it if needed. |
| `move <name>` | `move work` | Move the focused window to the named workspace and follow it there. |
| `resize <width> <height>` | `resize 1280 720` | Resize the focused window using the given width and height in pixels. |
| `resize <height>p` | `resize 720p` | Resize the focused window using a 16:9 size. For example, `720p` uses 1280 × 720 pixels. |

Workspace names accept lowercase ASCII letters (`a`–`z`). Separate the command and its arguments with single spaces.

## Hyprland keybinding

From the project directory, create a symlink to the executable script:

```sh
mkdir -p "$HOME/bin"
ln -s "$PWD/main.ts" "$HOME/bin/hypr-quickcmd"
```

Add this to your Hyprland Lua config after defining `mod`, for example as `"SUPER"`:

```lua
hl.bind(mod .. " + I", hl.dsp.exec_cmd("~/bin/hypr-quickcmd"))
```

## Development

```sh
pnpm install --frozen-lockfile
pnpm exec tsc --noEmit
pnpm exec eslint .
```
