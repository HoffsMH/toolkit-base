# Every zsh reads this, including the non-interactive shell ssh runs a command
# in (herdr --remote starts its server that way). vi is not installed; keep
# Omarchy's value in graphical sessions.
export EDITOR="${EDITOR:-nvim}" VISUAL="${VISUAL:-nvim}"
# A herdr server started before the uwsm session env lacks OMARCHY_PATH, and
# its panes inherit that; omarchy-* scripts then fail on an unbound variable.
[[ -z $OMARCHY_PATH && -r /usr/share/omarchy/default/bash/env-bootstrap ]] &&
  source /usr/share/omarchy/default/bash/env-bootstrap
# macOS lazygit reads ~/Library/Application Support otherwise.
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"
