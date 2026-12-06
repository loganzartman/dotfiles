setopt autocd
export PATH="$PATH:$HOME/.local/bin"

# load zgenom
source "${HOME}/.zgenom/zgenom.zsh"
if ! zgenom saved; then
  # specify plugins here
  zgenom load zsh-users/zsh-history-substring-search
  zgenom load zsh-users/zsh-syntax-highlighting
  zgenom load trystan2k/zsh-tab-title
  zgenom load tinted-theming/base16-shell

  zgenom clone junegunn/fzf
  zgenom clone ajeetdsouza/zoxide

  # generate the init script from plugins above
  zgenom save
fi

# zsh-history-substring-search configuration
bindkey "$terminfo[kcuu1]" history-substring-search-up
bindkey "$terminfo[kcud1]" history-substring-search-down
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1

# setup fzf
export PATH="$PATH:$ZGEN_DIR/junegunn/fzf/___/bin"
if ! type "fzf" > /dev/null; then
  $ZGEN_DIR/junegunn/fzf/___/install --bin
fi
source <(fzf --zsh)

# setup zoxide
if ! type "zoxide" > /dev/null; then
  $ZGEN_DIR/ajeetdsouza/zoxide/___/install.sh
fi
eval "$(zoxide init zsh)"

# terminal colors
source "$ZGEN_DIR/tinted-theming/base16-shell/___/profile_helper.sh" 2>/dev/null
source "$HOME/.config/theme-util.zsh"
theme system

# platform-specific setup
case "$(uname -s)" in
  Darwin)
    # macOS
    export PATH="/opt/homebrew/bin:$PATH"
    export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
    if [[ -r "$HOME/.cargo/env" ]]; then
      . "$HOME/.cargo/env"
    fi
    eval "$(ssh-agent -s)" > /dev/null 2>&1
    ;;
  Linux)
    # Linux
    export PATH="$PATH:/usr/bin/code:$HOME/.local/bin/code"
    # prefer the systemd ssh-agent (SSH_AUTH_SOCK from ~/.config/environment.d/ssh.conf);
    # fall back to a per-shell agent where that isn't set up (e.g. ssh sessions, servers)
    [ -S "$SSH_AUTH_SOCK" ] || eval "$(ssh-agent -s)" > /dev/null 2>&1
    ;;
esac

# autoinstall nvm
export NVM_DIR="$HOME/.nvm"
NVM_TARGET_VER="${NVM_TARGET_VER:-0.41.0}"
if [ ! -d "$NVM_DIR" ]; then
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/v${NVM_TARGET_VER}/install.sh" | PROFILE=/dev/null bash
fi
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# vim bindings
bindkey -v

# ffmpeg
vid2gif() {
  ffmpeg -i $1 \
    -vf "fps=15,scale=trunc(iw*3/4):-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" \
    -loop 0 $2
}

# git config
git config --global push.autoSetupRemote true
git config --global merge.conflictstyle diff3

# git aliases; not much, but they're mine
alias g=git

git_default_branch() {
  git config --get init.defaultBranch
}

git_current_remote() {
  git rev-parse --abbrev-ref --symbolic-full-name @{u} | sed 's/\/.*//'
}

gpro() {
  git pull --rebase "$(git_current_remote)" $1
}

gfo() {
  git fetch "$(git_current_remote)" "$1:$1"
}

grm() {
  git rebase "$@" "$(git merge-base HEAD main)"
}

gpf() {
  git push --force-with-lease
}

git_delete() {
  git rebase --rebase-merges --onto $1^ $1
}

git_checkout_chunks() {
  git checkout "$1" -- ${@:2}
  git reset ${@:2}
  git add -p ${@:2}
  git restore .
}

killport() {
  kill -9 $(lsof -t -i:$1)
}

lsport() {
  lsof -i:$1
}

relock() {
  git fetch origin main:main
  git checkout main -- $(git rev-parse --show-toplevel)/pnpm-lock.yaml
  pnpm -w install
}

if [[ -r "${HOME}/.zshrc-local" ]]; then
  source ${HOME}/.zshrc-local
fi

# Starship auto-install
if ! command -v starship &>/dev/null; then
  echo "Installing starship..."
  mkdir -p ~/.local/bin
  curl -sS https://starship.rs/install.sh | sh -s -- -b ~/.local/bin -y
fi
eval "$(starship init zsh)"


export HUSKY=0

# pnpm
export PNPM_HOME="/Users/logan/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
