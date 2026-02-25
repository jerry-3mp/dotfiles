# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Load private config (gitignored — machine/employer-specific values)
[[ -f ~/.zshrc.private ]] && source ~/.zshrc.private

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)
plugins+=(zsh-nvm)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# libpq
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# Fix Apple silicon related issues on fork
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES

# Use Bundled Maven from Intellij
# libpq
export PATH="$HOME/Applications/IntelliJ IDEA Ultimate.app/Contents/plugins/maven/lib/maven3/bin:$PATH"

# aws completion
autoload -Uz bashcompinit && bashcompinit
autoload -Uz compinit && compinit
complete -C "$(command -v aws_completer)" aws

# aws profile
export AWS_PROFILE=k8s

# ngrok completion
if command -v ngrok &>/dev/null; then
  eval "$(ngrok completion)"
fi

# My Alias and functions
gcln() {
  git clone "$@"
}

gdif() {
  git diff "$@" > diff.txt
}

gdifn() {
  git diff --name-status "$@" > diff-name-status.txt 
}

gbld() {
  git --no-pager log --oneline --boundary ${1:+-n $1} develop..HEAD
}

gblm() {
  git --no-pager log --oneline --boundary ${1:+-n $1} main..HEAD
}

######################################################################
# gwtc / gwtl — Git worktree workflow (JetBrains Open Task friendly)
#
# IMPORTANT:
# - oh-my-zsh git plugin defines: alias gwta='git worktree add'
# - We are using gwtc (create) to avoid collisions with gwta.
######################################################################
unalias gwtc 2>/dev/null
unalias gwtl 2>/dev/null

######################################################################
# gwtc — Git Worktree Create + Safe Links + Choose IDE
#
# Folder convention:
#   default (no name):  ../<repo>-wt-<derived-from-branch>
#   with name:          ../<repo>-wt-<name>
#
# Flow:
# 1) Current branch (must NOT be detached) is the branch to check out in the new worktree.
# 2) Auto-detects base branch the current branch was created from using reflog:
#    "branch: Created from <base>"
#    - fallback: ${GWTC_BASE_FALLBACK:-develop}
# 3) Pushes current branch to remote (set upstream if missing).
# 4) Switches ROOT repo back to detected base (free the task branch).
# 5) Creates worktree and checks out the task branch there.
# 6) Symlinks local-only ignored files/folders FROM ROOT repo into the worktree (safe).
# 7) Optionally opens the worktree folder in a chosen JetBrains IDE:
#    - Pass: gwtc --ide rubymine <name>  or gwtc --ide idea <name>
#    - If omitted and multiple launchers exist, will prompt (TTY only)
#
# Config:
#   export GWTC_LINK_ITEMS=(.env.local config/master.key Procfile.local storage)
#   export GWTC_BASE_FALLBACK=develop
#   export GWTC_REMOTE=origin
#   export GWTC_AUTO_OPEN=1
#   export GWTC_DEFAULT_IDE=rubymine   # or idea
######################################################################

export GWTC_LINK_ITEMS=(
  .env.development.local
  .env.test.local
  config/master.key
  .idea/runConfigurations
  CLAUDE.md
  local
  Procfile.local
)

_gwtc_detect_base() {
  local branch="$1"
  local fallback="${GWTC_BASE_FALLBACK:-develop}"

  [[ -z "$branch" ]] && { echo "$fallback"; return 0; }

  local created_from
  created_from="$(
    git reflog show --pretty='%gs' "$branch" 2>/dev/null | \
      awk '
        /^branch: Created from / {
          sub(/^branch: Created from /, "", $0);
          print $0;
          exit
        }
      '
  )"

  local base="$created_from"
  [[ -z "$base" ]] && base="$fallback"

  # Normalize origin/foo -> foo if local exists
  if [[ "$base" == origin/* ]]; then
    local stripped="${base#origin/}"
    if git show-ref --verify --quiet "refs/heads/$stripped"; then
      base="$stripped"
    fi
  fi

  # Must exist locally to switch; otherwise fallback
  if git show-ref --verify --quiet "refs/heads/$base"; then
    echo "$base"
  else
    echo "$fallback"
  fi
}

_gwtc_link_from_root() {
  local target="$1"
  [[ -z "$target" ]] && { echo "usage: _gwtc_link_from_root <worktree-path>"; return 2; }
  [[ ! -d "$target" ]] && { echo "target path not found: $target"; return 2; }

  local root
  root="$(
    git worktree list --porcelain 2>/dev/null | awk '
      $1=="worktree" { print $2; exit }
    '
  )"
  [[ -z "$root" ]] && root="$(git rev-parse --show-toplevel 2>/dev/null)"
  [[ -z "$root" ]] && { echo "not in a git repo"; return 2; }

  local -a items
  if (( ${+GWTC_LINK_ITEMS} )); then
    items=("${GWTC_LINK_ITEMS[@]}")
  else
    items=(.env.local config/master.key)
  fi

  echo "Local-only symlink setup (from root repo):"
  echo "  root:   $root"
  echo "  target: $target"
  echo "  items:  ${items[*]}"

  local item src dst
  for item in "${items[@]}"; do
    src="$root/$item"
    dst="$target/$item"

    if [[ ! -e "$src" ]]; then
      echo "  SKIP (missing in root repo): $item"
      echo "        expected at: $src"
      continue
    fi

    mkdir -p "$(dirname "$dst")" || { echo "  FAIL: mkdir $(dirname "$dst")"; continue; }

    # SAFETY: never overwrite real files/folders; only replace symlinks
    if [[ -e "$dst" && ! -L "$dst" ]]; then
      echo "  REFUSE: destination exists and is not a symlink:"
      echo "          $dst"
      echo "          move/remove it manually if you want gwtc to manage it."
      continue
    fi

    ln -sfn "$src" "$dst" && echo "  linked: $item"
  done
}

_gwtc_available_ide_cmds() {
  local -a candidates=(rubymine idea pycharm webstorm phpstorm goland clion rider)
  local -a found=()
  local c
  for c in "${candidates[@]}"; do
    if command -v "$c" >/dev/null 2>&1; then
      found+=("$c")
    fi
  done
  printf "%s\n" "${found[@]}"
}

_gwtc_choose_ide_cmd() {
  local explicit="$1"

  if [[ -n "$explicit" ]]; then
    if command -v "$explicit" >/dev/null 2>&1; then
      echo "$explicit"
      return 0
    fi
    echo ""
    return 0
  fi

  if [[ -n "${GWTC_DEFAULT_IDE:-}" ]] && command -v "$GWTC_DEFAULT_IDE" >/dev/null 2>&1; then
    echo "$GWTC_DEFAULT_IDE"
    return 0
  fi

  local -a avail
  avail=("${(@f)$(_gwtc_available_ide_cmds)}")

  if (( ${#avail[@]} == 0 )); then
    echo ""
    return 0
  fi
  if (( ${#avail[@]} == 1 )); then
    echo "${avail[1]}"
    return 0
  fi

  if [[ -t 0 && -t 1 ]]; then
    echo "Multiple JetBrains IDE launchers found on PATH:"
    local i
    for i in {1..${#avail[@]}}; do
      echo "  $i) ${avail[$i]}"
    done
    echo -n "Choose IDE to open worktree (1-${#avail[@]}), or press Enter to skip: "
    local choice
    read -r choice
    if [[ -z "$choice" ]]; then
      echo ""
      return 0
    fi
    if [[ "$choice" =~ '^[0-9]+$' ]] && (( choice >= 1 && choice <= ${#avail[@]} )); then
      echo "${avail[$choice]}"
      return 0
    fi
    echo ""
    return 0
  fi

  echo "${avail[1]}"
}

_gwtc_open_in_ide() {
  local dir="$1"
  local ide_cmd="$2"
  [[ -z "$dir" || ! -d "$dir" ]] && return 0

  local cmd
  cmd="$(_gwtc_choose_ide_cmd "$ide_cmd")"

  if [[ -n "$cmd" ]]; then
    "$cmd" "$dir" >/dev/null 2>&1 &!
    echo "Opened in JetBrains: $cmd $dir"
    return 0
  fi

  echo "NOTE: Not opening worktree automatically."
  echo "      To choose an IDE, run: gwtc --ide rubymine <name>  (or --ide idea)"
  echo "      Or set: export GWTC_DEFAULT_IDE=rubymine"
}

_gwtc_derive_name_from_branch() {
  local branch="$1"
  local name

  # Extract ticket ID patterns: eng-1234, ENG-1234, JIRA-123, etc.
  if [[ "$branch" =~ [a-zA-Z]+-[0-9]+ ]]; then
    name="${MATCH:l}"  # lowercase the match
  else
    # Fallback: take first segment after type/ prefix, max 20 chars
    name="${branch##*/}"           # remove prefix (feature/, bugfix/)
    name="${name:0:20}"            # truncate
  fi

  name="${name//[^A-Za-z0-9._-]/-}"
  echo "$name"
}

_gwtc_resolve_dir() {
  local repo="$1"
  local base_name="$2"
  local base_dir="../${repo}-wt-${base_name}"

  # If base doesn't exist, use it
  if [[ ! -e "$base_dir" ]]; then
    echo "$base_dir"
    return 0
  fi

  # Otherwise find next available suffix
  local i=2
  while [[ -e "${base_dir}-${i}" ]]; do
    ((i++))
  done
  echo "${base_dir}-${i}"
}

gwtc() {
  local ide_opt=""
  local no_open=0

  while [[ $# -gt 0 ]]; do
    case "$1" in
      -i|--ide)
        ide_opt="$2"
        shift 2
        ;;
      --no-open)
        no_open=1
        shift
        ;;
      -h|--help)
        echo "usage: gwtc [--ide <launcher>] [--no-open] [name]"
        return 0
        ;;
      --)
        shift
        break
        ;;
      -*)
        echo "unknown option: $1"
        return 2
        ;;
      *)
        break
        ;;
    esac
  done

  local provided_name="$1"
  local remote="${GWTC_REMOTE:-origin}"

  local root repo branch
  root="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "not in a git repo"; return 2; }
  repo="$(basename "$root")"
  branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null)" || { echo "detached HEAD (no branch)"; return 2; }

  local base
  base="$(_gwtc_detect_base "$branch")"

  # Block ONLY when TRACKED files are dirty
  if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "tracked files not clean. commit/stash tracked changes first, then re-run."
    return 2
  fi

  local name
  if [[ -n "$provided_name" ]]; then
    name="$provided_name"
  else
    name="$(_gwtc_derive_name_from_branch "$branch")"
  fi

  local dir
  dir="$(_gwtc_resolve_dir "$repo" "$name")"

  echo "gwtc:"
  echo "  repo:    $repo"
  echo "  branch:  $branch"
  echo "  base:    $base (auto-detected; fallback: ${GWTC_BASE_FALLBACK:-develop})"
  echo "  path:    $dir"
  echo "  remote:  $remote"

  # Push current branch (set upstream if missing)
  if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
    git push "$remote" "$branch" || echo "WARN: push failed (continuing anyway)"
  else
    git push -u "$remote" "$branch" || echo "WARN: push -u failed (continuing anyway)"
  fi

  git switch "$base" || { echo "failed to switch root to '$base'"; return 2; }
  git worktree add "$dir" "$branch" || { echo "failed to create worktree"; return 2; }

  _gwtc_link_from_root "$dir" || echo "WARN: local-only setup had issues (see output above)"

  echo "Done. Worktree: $dir"

  if [[ "$no_open" -eq 0 && "${GWTC_AUTO_OPEN:-1}" == "1" ]]; then
    _gwtc_open_in_ide "$dir" "$ide_opt"
  fi
}

######################################################################
# gwtl — Git Worktree Link (re-link local-only items from ROOT into a worktree)
#
# Usage:
#   gwtl                 # relink in current directory's repo/worktree
#   gwtl /path/to/wt     # relink into that worktree path explicitly
######################################################################
gwtl() {
  local target="$1"

  if [[ -z "$target" ]]; then
    target="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "not in a git repo"; return 2; }
  else
    if [[ "$target" != /* ]]; then
      target="$(cd "$target" 2>/dev/null && pwd)" || { echo "invalid path: $1"; return 2; }
    fi
  fi

  _gwtc_link_from_root "$target"
}

# PostgreSQL dump function - creates directory format backup
# Configure via .zshrc.private: LOCAL_DB_NAME, LOCAL_DB_PASSWORD, LOCAL_DB_PORT, LOCAL_DB_USER
pldump() {
  local timestamp=$(date +%F_%H%M%S)
  local backup_path="local/backups/${LOCAL_DB_NAME}_${timestamp}"

  echo "Creating backup: ${backup_path}"
  PGPASSWORD=$LOCAL_DB_PASSWORD pg_dump -h 127.0.0.1 -p $LOCAL_DB_PORT -U $LOCAL_DB_USER -d $LOCAL_DB_NAME -Fd -j 8 --verbose -f "${backup_path}"

  if [ $? -eq 0 ]; then
    echo "✅ Backup completed: ${backup_path}"
  else
    echo "❌ Backup failed"
  fi
}

# PostgreSQL restore function - restores from directory format backup
plrestore() {
  if [ -z "$1" ]; then
    echo "Usage: jrestore <backup_directory>"
    echo "Available backups:"
    ls -la local/backups/ | grep $LOCAL_DB_NAME
    return 1
  fi
  
  local backup_path="$1"
  
  # Add local/backups/ prefix if not provided
  if [[ "$backup_path" != local/backups/* ]]; then
    backup_path="local/backups/${backup_path}"
  fi
  
  if [ ! -d "$backup_path" ]; then
    echo "❌ Backup directory not found: ${backup_path}"
    return 1
  fi
  
  echo "Restoring from: ${backup_path}"
  PGPASSWORD=$LOCAL_DB_PASSWORD pg_restore -h 127.0.0.1 -p $LOCAL_DB_PORT -U $LOCAL_DB_USER --clean -d $LOCAL_DB_NAME -j 8 --verbose "${backup_path}"
  
  if [ $? -eq 0 ]; then
    echo "✅ Restore completed from: ${backup_path}"
  else
    echo "❌ Restore failed"
  fi
}

railstree() {
  {
    # Include all relevant files (excluding noisy dirs and less informative content)
    fd . \
      --type f \
      --hidden \
      --exclude .git \
      --exclude log \
      --exclude tmp \
      --exclude storage \
      --exclude vendor \
      --exclude node_modules \
      --exclude attack_resources \
      --exclude public/outlook-assets \
      --exclude public/template_csvs \
      --exclude "*.log" \
      --exclude "*.tmp" \
      --exclude "*.swp" \
      --exclude "*.DS_Store" \
      --exclude app/assets/fonts \
      --exclude app/assets/images \
      --exclude coverage \
      --exclude spec \
      --exclude test \
      --exclude db/migrate \
      --exclude config/locales

    # Include directories to preserve structure for context (even if files excluded)
    fd . \
      --type d \
      --hidden \
      --exclude .git \
      --exclude log \
      --exclude tmp \
      --exclude storage \
      --exclude vendor \
      --exclude node_modules \
      --exclude attack_resources \
      --exclude public/outlook-assets \
      --exclude public/template_csvs \
      --exclude "*.log" \
      --exclude "*.tmp" \
      --exclude "*.swp" \
      --exclude "*.DS_Store" \
      --exclude coverage
  } | sort -u | tree -F --fromfile | sed 's/ / /g' > railstree.txt
}

swtchtree() {
  tree -I 'target' ./ | sed 's/ / /g' > tree.txt
}
