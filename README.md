# Rex Floax

A worse version of the tmux [floax](https://github.com/omerxx/tmux-floax) plugin by [**omerxx**](https://github.com/omerxx) implemented in [Rex](https://www.superlogical.com/rex).

Press a key to open a floating terminal over your current tab. Press it again to hide it. Press it a third time and you're back in the same shell, with everything still running.

## Features

- Toggles a floating terminal in the active window
- Keeps the shell alive while hidden
- Starts in the working directory of the pane you opened it from
- Survives splitting inside it and closing the original pane
- One floax per window (tab)

## Install

1. Download `floax.lua` into your Rex config directory:

```sh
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

`bounds` is the position and size of the floating terminal as fractions of the window, each between 0 and 1. `x` and `y` are the top-left corner. `x + width` and `y + height` can't exceed 1.

## Limitations

- Each window has its own floax. It isn't one terminal shared across tabs.
- The layer id is only kept in memory. If the script reloads while floax is open and its original pane has been closed, the next press creates a second layer.
- Any other floating terminal labeled `floax` in the same window will conflict with it.
