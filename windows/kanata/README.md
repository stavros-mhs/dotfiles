# Kanata: Colemak-DH on the laptop keyboard

`kanata.kbd` is a mapping of the Chocofi's **`_CHARS` layer, the topmost layer in
[`chocofi/keymap.c`](../../chocofi/keymap.c)**, onto the laptop's built-in keyboard.
The Chocofi's firmware already sends Colemak-DH letters, so with kanata running both keyboards type the same letters.

Only the letter keys and `;` are remapped. Every other key, and every modifier, passes through unchanged.
The Chocofi's home-row mods (hold A/R/S/T and N/E/I/O for GUI/Alt/Shift/Ctrl) are **not** copied to the laptop.

```
QWERTY key:   q w e r t   y u i o p      Colemak-DH:   q w f p b   j l u y ;
              a s d f g   h j k l ;                    a r s t g   m n e i o
              z x c v b   n m                          z x c d v   k h
```

## Using it

| What | How |
|---|---|
| Turn Colemak off (before plugging in the Chocofi) | hold **Left Ctrl + Space + Esc** |
| Turn Colemak back on | Start menu -> **Colemak on** |

- **At sign-in** it starts by itself, but only when the Chocofi isn't plugged in. Otherwise kanata would remap the Chocofi's letters a second time.
- **What stays QWERTY:** kanata doesn't remap the sign-in screen, admin prompts or admin windows.
- **The off-switch combo** is read *before* the remap, so it's the physical Left Ctrl, Space and Esc keys.

## Files

| File | Installed to | What it does |
|---|---|---|
| `kanata.kbd` | `%APPDATA%\kanata\` | the mapping |
| `colemak-on.ps1` | `%APPDATA%\kanata\` | starts kanata unless it's already running or the Chocofi is plugged in; logs to `colemak-on.log` |

`windows\install.ps1` copies both files. The sign-in entry and the Start-menu shortcut are in the main README checklist (Keyboard).
Kanata itself comes from winget (`jtroo.kanata_gui`, the ARM64 build).
