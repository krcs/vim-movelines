# vim-movelines

Vim plugin for moving lines in normal and visual mode.

### Installation

If you use vim-plug add Plug to your config
`Plug 'krcs/vim-movelines'`

Or just copy `plugin/MoveLines.vim` into `~/.vim/plugin` or `$HOME/vimfiles/plugin` directory.

### Mappings

The plugin doesn't map any keys itself. Map the `<Plug>` mappings to the keys you like,
I am using Alt+[hjkl]:

```vim
nmap <A-k> <Plug>(MoveLineUp)
nmap <A-j> <Plug>(MoveLineDown)
nmap <A-h> <Plug>(MoveLineLeft)
nmap <A-l> <Plug>(MoveLineRight)

xmap <A-k> <Plug>(MoveLinesUp)
xmap <A-j> <Plug>(MoveLinesDown)
xmap <A-h> <Plug>(MoveLinesLeft)
xmap <A-l> <Plug>(MoveLinesRight)
```

In Neovim with Lua:

```lua
vim.keymap.set('n', '<A-k>', '<Plug>(MoveLineUp)')
vim.keymap.set('n', '<A-j>', '<Plug>(MoveLineDown)')
vim.keymap.set('n', '<A-h>', '<Plug>(MoveLineLeft)')
vim.keymap.set('n', '<A-l>', '<Plug>(MoveLineRight)')

vim.keymap.set('x', '<A-k>', '<Plug>(MoveLinesUp)')
vim.keymap.set('x', '<A-j>', '<Plug>(MoveLinesDown)')
vim.keymap.set('x', '<A-h>', '<Plug>(MoveLinesLeft)')
vim.keymap.set('x', '<A-l>', '<Plug>(MoveLinesRight)')
```

A count moves further, e.g. `3<A-j>` moves the line 3 lines down.

### Behaviour

* **Normal mode:** up/down moves the current line, the cursor goes with it.
  Right inserts a space before the cursor and left removes whitespace before the cursor,
  so the text from the cursor onwards moves sideways. Left never deletes anything but whitespace.
* **Visual mode:** up/down moves the selected lines, and they stay selected so you can
  keep moving them. Right indents the lines by a space (blank lines stay empty),
  left removes one leading whitespace character.
* Registers are never touched, your own mappings don't interfere,
  and each move is a single undo step.

### Functions

The mappings call these functions, which you can also call yourself:

* `MoveLineNormal(direction [, count])`
* `MoveLinesVisual(direction [, count])`, with a range, e.g. `:'<,'>call MoveLinesVisual("d")`

`direction` is Up, Down, Left or Right: the word or only its first letter, in any case.
`count` defaults to the count typed before the mapping.

### Examples

#### Normal mode

![Normal mode](/MoveLinesNormal.gif)

#### Visual mode

![Visual mode](/MoveLinesVisual.gif)

### License
Same as Vim. See `:h license`
