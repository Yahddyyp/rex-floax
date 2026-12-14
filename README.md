# Rex Floax

A worse version of the tmux [floax](https://github.com/omerxx/tmux-floax) plugin by [omerxx](https://github.com/omerxx) implemented for [rex](https://www.superlogical.com/rex).

![preview](assets/preview.png)

Press a key to open a floating terminal over your current tab. Press it again to hide it. Press it a third time and you're back in the same shell, with everything still running.

## Features

- Toggles a floating terminal in the active window
- Keeps the shell alive while hidden
- Starts in the working directory of the pane you opened it from
- Survives splitting inside it and closing the original pane
- One floax per window (tab)

## Install

1. Download `floax.lua` into your Rex config directory:

```bash
curl -fsSL -o ~/.config/rex/floax.lua https://raw.githubusercontent.com/Yahddyyp/rex-floax/refs/heads/main/floax.lua
```

2. Load it from your `init.lua`:

```lua
require("floax")
```

3. Bind the `floax` action to a key:

```lua
rex.bind("ctrl+a>g", "floax")
```

## Configuration

Edit the `FLOAX` table at the top of `floax.lua`:

```lua
local FLOAX = {
  bounds = { 0.1, 0.1, 0.8, 0.8 }, -- { x, y, width, height }
}
```

`bounds` is { x, y, width, height }, each a fraction of the window from 0 to 1.
x is the distance from the window's left edge and y is the distance from its top edge, which places the terminal's top-left corner.
width and height are its size. The terminal has to fit inside the window, so x + width and y + height can't exceed 1.

## Limitations

- Each window has its own floax. It isn't one terminal shared across tabs.
- The layer id is only kept in memory. If the script reloads while floax is open and its original pane has been closed, the next press creates a second layer.
- Any other floating terminal labeled `floax` in the same window will conflict with it.

<p align="center"><a href="https://github.com/Yahddyyp/rex-floax/blob/main/LICENSE"><img src="https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=MIT&logoColor=cdd6f4&colorA=1e1e2e&colorB=cba6f7"/></a></p>
