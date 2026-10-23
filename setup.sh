#!/bin/bash

# Detect package manager and set variables
if command -v apt &> /dev/null; then
    PM="apt"
    PACKAGES="vim fzf ripgrep fd-find bat htop btop ncdu tree jq zoxide trash-cli duf"
    FD_CMD="fdfind"
    BAT_CMD="batcat"
elif command -v dnf &> /dev/null; then
    PM="dnf"
    PACKAGES="vim fzf ripgrep fd-find bat htop btop ncdu tree jq zoxide trash-cli duf"
    FD_CMD="fd"
    BAT_CMD="bat"
elif command -v yum &> /dev/null; then
    PM="yum"
    PACKAGES="vim fzf ripgrep fd-find bat htop btop ncdu tree jq zoxide trash-cli duf"
    FD_CMD="fd"
    BAT_CMD="bat"
elif command -v pacman &> /dev/null; then
    PM="pacman"
    PACKAGES="vim fzf ripgrep fd bat htop btop ncdu tree jq zoxide trash-cli duf"
    FD_CMD="fd"
    BAT_CMD="bat"
else
    echo "Unknown package manager"
    exit 1
fi

# fzf --bash only exists in fzf >= 0.48; older distro packages ship script files instead
FZF_INIT='if fzf --bash &>/dev/null; then
  eval "$(fzf --bash)"
else
  for f in /usr/share/doc/fzf/examples/key-bindings.bash /usr/share/fzf/key-bindings.bash \
           /usr/share/fzf/shell/key-bindings.bash /usr/share/fzf/completion.bash; do
    [ -f "$f" ] && source "$f"
  done
fi'

echo "Detected: $PM"
echo "Installing packages..."

# Update first
if [ "$PM" = "apt" ]; then
    sudo apt update
elif [ "$PM" = "dnf" ] || [ "$PM" = "yum" ]; then
    sudo $PM install -y epel-release 2>/dev/null || true
fi

# Install packages one by one so one failure doesn't stop the rest
for pkg in $PACKAGES; do
    echo "Installing $pkg..."
    if [ "$PM" = "apt" ]; then
        sudo apt install -y "$pkg" 2>/dev/null || echo "Failed to install $pkg, continuing..."
    elif [ "$PM" = "dnf" ] || [ "$PM" = "yum" ]; then
        sudo $PM install -y "$pkg" 2>/dev/null || echo "Failed to install $pkg, continuing..."
    elif [ "$PM" = "pacman" ]; then
        sudo pacman -S --noconfirm "$pkg" 2>/dev/null || echo "Failed to install $pkg, continuing..."
    fi
done

# Install tldr via pip (not in most repos)
echo "Installing tldr via pip..."
pip3 install tldr --break-system-packages 2>/dev/null || true

# Backup existing bashrc
cp ~/.bashrc ~/.bashrc.bak

# Clean up ALL old config (both inside and outside markers)
sed -i '/# CLI_TOOLS_START/,/# CLI_TOOLS_END/d' ~/.bashrc
sed -i '/^export EDITOR=vim$/d' ~/.bashrc
sed -i '/^export VISUAL=vim$/d' ~/.bashrc
sed -i '/^alias fd=/d' ~/.bashrc
sed -i '/^alias bat=/d' ~/.bashrc
sed -i '/eval.*fzf/d' ~/.bashrc
sed -i '/^export FZF_DEFAULT_OPTS/d' ~/.bashrc
sed -i '/^# Interactive file open$/,/^}$/d' ~/.bashrc
sed -i '/^fo() {$/,/^}$/d' ~/.bashrc
sed -i '/export PATH=.*\.local\/bin/d' ~/.bashrc

# Remove empty lines at end of file
sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' ~/.bashrc

# Append config to bashrc
cat >> ~/.bashrc << EOF

# CLI_TOOLS_START - do not remove this line
export EDITOR=vim
export VISUAL=vim
export PATH="\$HOME/.local/bin:\$PATH"
export FZF_DEFAULT_OPTS="--color=dark"
$FZF_INIT

alias fd="$FD_CMD"
alias bat="$BAT_CMD"

# fo - fuzzy find and open files
fo() {
  local hidden=""
  local dir="."
  local depth=5

  while [[ \$# -gt 0 ]]; do
    case "\$1" in
      -a) hidden="-H"; shift ;;
      -d) depth="\$2"; shift 2 ;;
      *) dir="\$1"; shift ;;
    esac
  done

  local file
  file=\$($FD_CMD \$hidden -d \$depth -t f . "\$dir" | fzf --preview '$BAT_CMD --color=always {}')
  [[ -n "\$file" ]] && \${EDITOR:-vim} "\$file"
}

# fcd - cd into directory with fuzzy search
fcd() {
  local dir
  dir=\$($FD_CMD -t d \${1:-.} | fzf)
  [[ -n "\$dir" ]] && cd "\$dir"
}

# rgo - search inside files, preview, open at line
rgo() {
  local result file line
  result=\$(rg --line-number "\$1" | fzf --delimiter=:)
  file=\$(echo "\$result" | cut -d: -f1)
  line=\$(echo "\$result" | cut -d: -f2)
  [[ -n "\$file" ]] && \${EDITOR:-vim} "+\$line" "\$file"
}

# fkill - kill process with fuzzy search
fkill() {
  local pid
  pid=\$(ps aux | fzf | awk '{print \$2}')
  [[ -n "\$pid" ]] && kill -9 "\$pid"
}

# fbr - git checkout branch with fuzzy search
fbr() {
  local branch
  branch=\$(git branch -a | fzf | sed 's/^..//' | sed 's/remotes\/origin\///')
  [[ -n "\$branch" ]] && git checkout "\$branch"
}
# CLI_TOOLS_END - do not remove this line
EOF

# Setup vim config - overwrite to ensure correct config
echo "Setting up vim config..."

cat > ~/.vimrc << 'VIMEOF'
source $VIMRUNTIME/defaults.vim
colorscheme slate
set relativenumber
set number
VIMEOF

sudo bash -c 'cat > /root/.vimrc << VIMEOF
source \$VIMRUNTIME/defaults.vim
colorscheme slate
set relativenumber
set number
VIMEOF'

if [ -d /etc/vim ]; then
    sudo bash -c 'cat > /etc/vim/vimrc.local << VIMEOF
source \$VIMRUNTIME/defaults.vim
colorscheme slate
set relativenumber
set number
VIMEOF'
fi

# Set vim as system default editor
sudo update-alternatives --set editor /usr/bin/vim.basic 2>/dev/null || true

echo "Done! Run: source ~/.bashrc"