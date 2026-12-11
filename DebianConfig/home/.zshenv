# ZDOTDIR - zsh config directory (所有 zsh 场景生效)
export ZDOTDIR="$HOME/.config/zsh"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm

# pyenv (for non-interactive)
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
