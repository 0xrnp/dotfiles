# Named Claude Code accounts.
#   claude                 default account (~/.claude)
#   claude <name> [args]   account in ~/.claude-profiles/<name>
#   claude-profile add <name> [--api-key] | list | key <name> | rm <name>
#
# An API-key profile can also have a .env file with extra environment for
# gateways, e.g. ANTHROPIC_BASE_URL and ANTHROPIC_MODEL for OpenRouter. It is
# sourced in a subshell, so it never leaks into the interactive shell.

CLAUDE_PROFILES_DIR="$HOME/.claude-profiles"

# Shared from ~/.claude so any account can pick up the same work: instructions,
# skills, hooks, plugins, session transcripts and memory (projects), rewind
# checkpoints and prompt history. Logins and MCP servers stay per profile.
_CLAUDE_PROFILE_SHARED=(
  CLAUDE.md RTK.md settings.json skills hooks plugins agents commands
  projects file-history session-env history.jsonl
)

_claude_profile_service() { print -r -- "claude-profile:$1"; }

claude() {
  local name=$1 dir="$CLAUDE_PROFILES_DIR/$1"
  if [[ -n $name && $name != -* && -d $dir ]]; then
    shift
    if [[ -f $dir/.api-key-profile ]]; then
      # The key is fetched by apiKeyHelper, so it never sits in the environment
      # that Claude passes to Bash tool commands and hooks.
      # Profile names are [a-z0-9-], so the command needs no quoting inside JSON.
      local helper="security find-generic-password -a $USER -s $(_claude_profile_service $name) -w"
      local settings="{\"apiKeyHelper\": \"$helper\"}"
      # An optional picker.json (a "modelPicker" lineup) limits /model to those
      # rows for this profile only, without touching the shared settings.json.
      if [[ -f $dir/picker.json ]]; then
        settings=$(jq -c --arg h "$helper" '. + {apiKeyHelper: $h}' "$dir/picker.json") || return 1
      fi
      (
        set -a; [[ -f $dir/.env ]] && source "$dir/.env"; set +a
        CLAUDE_CONFIG_DIR=$dir command env -u ANTHROPIC_API_KEY claude \
          --settings "$settings" "$@"
      )
    else
      CLAUDE_CONFIG_DIR=$dir command env -u ANTHROPIC_API_KEY claude "$@"
    fi
    return
  fi
  command claude "$@"
}

claude-profile() {
  local cmd=$1 name=$2 dir="$CLAUDE_PROFILES_DIR/$2" f
  case $cmd in
    add)
      if [[ ! $name =~ '^[a-z0-9][a-z0-9-]*$' ]]; then
        print -u2 "usage: claude-profile add <name> [--api-key]  (lowercase letters, digits, -)"
        return 1
      fi
      # A profile named like a Claude subcommand would hide that subcommand.
      if command claude --help | awk '/^Commands:/{f=1; next} f && /^  [a-z]/{print $1}' \
          | tr '|' '\n' | grep -qx -- "$name"; then
        print -u2 "claude-profile: '$name' is a claude subcommand, pick another name"
        return 1
      fi
      if [[ -e $dir ]]; then
        print -u2 "claude-profile: '$name' already exists at $dir"
        return 1
      fi
      mkdir -p -m 700 "$dir" || return 1
      for f in $_CLAUDE_PROFILE_SHARED; do
        [[ -e $HOME/.claude/$f ]] && ln -s "$HOME/.claude/$f" "$dir/$f"
      done
      if [[ $3 == --api-key ]]; then
        touch "$dir/.api-key-profile"
        claude-profile key "$name" || return 1
        print "Created '$name' (API key). Start it with: claude $name"
      else
        print "Created '$name'. Start it with: claude $name   then run /login"
      fi
      ;;
    key)
      if [[ ! -f $dir/.api-key-profile ]]; then
        print -u2 "claude-profile: '$name' is not an API key profile"
        return 1
      fi
      # -w with no value makes security prompt for the key, keeping it out of
      # shell history and the process list.
      print "Paste the API key for '$name' (asked twice):"
      security add-generic-password -U -a "$USER" -s "$(_claude_profile_service $name)" \
        -l "Claude Code profile $name" -w
      ;;
    list|ls|"")
      print "default\tsubscription\t$HOME/.claude"
      for dir in $CLAUDE_PROFILES_DIR/*(N/); do
        if [[ -f $dir/.api-key-profile ]]; then f="api key"; else f="subscription"; fi
        print "${dir:t}\t$f\t$dir"
      done
      ;;
    rm)
      if [[ -z $name || ! -d $dir ]]; then
        print -u2 "claude-profile: no profile '$name'"
        return 1
      fi
      read -q "?Remove profile '$name' with its login, history and memory? [y/N] " || { print; return 1; }
      print
      if [[ -f $dir/.api-key-profile ]]; then
        security delete-generic-password -a "$USER" -s "$(_claude_profile_service $name)" >/dev/null 2>&1
      else
        CLAUDE_CONFIG_DIR=$dir command claude auth logout >/dev/null 2>&1
      fi
      rm -rf -- "$dir"
      print "Removed '$name'"
      ;;
    *)
      print -u2 "usage: claude-profile add <name> [--api-key] | list | key <name> | rm <name>"
      return 1
      ;;
  esac
}
