# Hardcode Homebrew prefix to avoid expensive $(brew --prefix) lookups
export HOMEBREW_PREFIX="/opt/homebrew"
eval "$($HOMEBREW_PREFIX/bin/brew shellenv zsh)"
# .zprofile and installers prepend the same dirs again; keep only the first copy.
typeset -U path PATH

# Environment Variables
export EDITOR=nvim-edit
export VISUAL=nvim-edit
export MANPAGER="nvim +Man!"
export MANWIDTH=999
export XDG_CONFIG_HOME="$HOME/.config"
unset LS_COLORS  # Let eza use its own theme.yml

# Fast PATH extensions
export PATH="$HOME/.local/bin:$HOME/.antigravity/antigravity/bin:$HOME/.pub-cache/bin:$PATH"

# --- Aliases ---
alias lg="lazygit"
alias ld="lazydocker"
alias dc="docker compose"
alias cft="cloudflared tunnel"
alias ls="eza --icons --group-directories-first"
alias l="eza --icons --long --group-directories-first --header --git"
alias ll="eza --icons --long --group-directories-first --header --git --inode --blocksize"
alias la="eza --icons --long --group-directories-first --header --git --inode --blocksize --all"
alias lT="eza --icons --tree --group-directories-first --all"
alias lt="eza --icons --tree --group-directories-first"

# Git aliases
alias gc="git commit -m"
alias gca="git commit -a -m"
alias gp="git push origin HEAD"
alias gpu="git pull origin"
alias gst="git status"
alias glog="git log --graph --topo-order --pretty='%w(100,0,6)%C(yellow)%h%C(bold)%C(black)%d %C(cyan)%ar %C(green)%an%n%C(bold)%C(white)%s %N' --abbrev-commit"
alias gdiff="git diff"
alias gco="git checkout"
alias gb="git branch"
alias gba="git branch -a"
alias gadd="git add"
alias ga="git add -p"
alias gcoall="git checkout -- ."
alias gr="git remote"
alias gre="git reset"
alias gif="git fetch"
alias gwl="git worktree list"
alias gwa="git worktree add"
alias gwr="git worktree remove"

# Terraform aliases
alias tf="terraform"
alias tfi="terraform init"
alias tfp="terraform plan"
alias tfa="terraform apply"
alias tfd="terraform destroy"
alias tfv="terraform validate"
alias tff="terraform fmt -recursive"
alias tfo="terraform output"
alias tfs="terraform show"
alias tfsl="terraform state list"
alias tfsh="terraform state show"
alias tfsm="terraform state mv"
alias tfsr="terraform state rm"
alias tfimp="terraform import"
alias tfr="terraform refresh"
alias tfw="terraform workspace"
alias tfws="terraform workspace select"
alias tfwl="terraform workspace list"
alias tfwn="terraform workspace new"
alias tfu="terraform force-unlock"
alias tfc="terraform console"
alias tfg="terraform graph"
alias tfclean="rm -rf .terraform .terraform.lock.hcl"

# Editor + FZF pickers
alias vim=nvim
alias vi=nvim
# (f) splits on newlines only, so names with spaces survive; a cancelled pick opens nothing.
ff() {
  local files=(${(f)"$(fzf -m --preview='bat --color=always {}')"})
  (( $#files )) && nvim "${files[@]}"
}
tvf() {
  local files=(${(f)"$(tv files)"})
  (( $#files )) && nvim "${files[@]}"
}
alias tx=tmux
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# --- Shell Initializations & Optimizations ---

# 1. Fast Starship Init
eval "$(starship init zsh)"

# 2. Fast Zoxide Init
eval "$(zoxide init zsh)"
alias cd=z

# 3. Atuin Init
eval "$(atuin init zsh)"

# 4. mise — Node + Python only. Flutter stays on FVM; Rust on rustup.
eval "$(/Users/rudranarayan/.local/bin/mise activate zsh)"

# 5. Zsh Autosuggestions (Using hardcoded Homebrew path)
source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# 6. FZF Config & Source
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude=.git --exclude=Documents --exclude=wallpapers --exclude=Application'
export FZF_DEFAULT_OPTS="\
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"
source <(fzf --zsh)

# 7. Completions: full rebuild at most once a day, otherwise load the dump as is (-C).
FPATH=$HOMEBREW_PREFIX/share/zsh-completions:$FPATH
autoload -Uz compinit
_zcompdump="$XDG_CONFIG_HOME/zsh/zcompdump-$ZSH_VERSION"
[[ -d ${_zcompdump:h} ]] || mkdir -p ${_zcompdump:h}
# A glob qualifier, so it must expand as an array: inside [[ ]] it would stay a literal string.
_zcompdump_stale=($_zcompdump(N.mh+24))
if [[ ! -s $_zcompdump || -n $_zcompdump_stale ]]; then
  compinit -d "$_zcompdump"
  touch "$_zcompdump"
else
  compinit -C -d "$_zcompdump"
fi
unset _zcompdump _zcompdump_stale

# --- Functions & Multiplexers ---

# Yazi 
function y() {
    local tmp="$(mktemp -t yazi-cwd.XXXXXX)"
    command yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && [ -d "$cwd" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# fastfetch (Run if launched in Ghostty or Alacritty)
if [[ -n "$GHOSTTY_RESOURCES_DIR" || -n "$ALACRITTY_WINDOW_ID" ]]; then
  fastfetch
fi

# Java
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
export PATH="$JAVA_HOME/bin:$PATH"

# AWS Profile
export AWS_PROFILE=homes-developer-737866084260

# Homes workspace: new app, backend and old app in one Zed window
alias homes-ws="zed ~/workspace/homes-ecosystem ~/workspace/homes/homes-api-app ~/workspace/homes/resident-mobile-app"

# Keep ~/.local/bin ahead of mise's node dir, as before (both have pnpm). With typeset -U
# this moves the entry to the front instead of adding a second copy.
path=($HOME/.local/bin $path)
export PATH=$PATH:$HOME/.maestro/bin


# Named Claude Code accounts: claude <profile>, claude-profile add|list|key|rm
source "$HOME/dotfiles/zsh/claude-profiles.zsh"

# md: open markdown in Obsidian when it lives in the vault (or a linked Repos/ or Agents/ folder), else in Zed.
# Keep in step with nvim lua/config/obsidian.lua.
md() {
  local vault="$HOME/Obsidian" f rel l t
  if (( $# == 0 )); then open "obsidian://open?vault=Obsidian&file=Home"; return; fi
  for f in "$@"; do
    f=${f:A}; rel=""
    if [[ $f == $vault/* ]]; then
      rel=${f#$vault/}
    else
      for l in $vault/{Repos,Agents}/*(N@); do
        t=${l:A}
        if [[ $f == $t || $f == $t/* ]]; then rel="${l:h:t}/${l:t}${f#$t}"; break; fi
      done
    fi
    if [[ -n $rel ]]; then
      open "obsidian://open?vault=Obsidian&file=$(python3 -c 'import sys,urllib.parse as u;print(u.quote(sys.argv[1]))' "$rel")"
    else
      zed "$f"
    fi
  done
}
