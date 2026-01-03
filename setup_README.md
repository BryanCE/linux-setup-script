# CLI Tools Setup

Run `~/bryan-setup.sh` on any new machine to install everything.

## Commands

### fo - fuzzy open file
```bash
fo              # search current dir
fo ~            # search home dir
fo -a           # include hidden files
fo -d 3         # limit depth to 3
fo -a -d 2 ~    # hidden files, 2 deep, in home
```

### fcd - fuzzy cd into directory
```bash
fcd             # search current dir
fcd ~           # search from home
fcd /var        # search from /var
```

### rgo - ripgrep + fuzzy + open at line
```bash
rgo "function"  # search for "function" in files
rgo "TODO"      # find all TODOs
rgo "import"    # find imports
```

### fkill - fuzzy kill process
```bash
fkill           # shows all processes, pick one to kill
```

### fbr - fuzzy git branch checkout
```bash
fbr             # shows all branches, pick one to checkout
```

## Keybindings

- `Ctrl+R` - fuzzy search command history

## Aliases

- `fd` - find files (fdfind on ubuntu)
- `bat` - cat with syntax highlighting (batcat on ubuntu)

## Raw commands
```bash
fd | fzf                                    # find file
fd -t d | fzf                               # find directory
fd -e js | fzf                              # find .js files
fd | fzf --preview 'bat --color=always {}'  # find with preview
cd $(fd -t d | fzf)                         # cd into selection
rg "search" | fzf                           # search in files
```

## Vim

- Relative line numbers enabled
- Colorscheme: slate
- Syntax highlighting on