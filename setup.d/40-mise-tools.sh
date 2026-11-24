#!/usr/bin/env bash
# Install the CLI tools named in ~/.config/mise/conf.d (claude, codex, gh,
# delta, herdr, ...). mise installs only what is missing, so reruns are quiet.
set -euo pipefail
command -v mise >/dev/null || { echo "mise not installed yet; skipped"; exit 0; }

# Omarchy's wrappers (~/.local/bin/claude etc.) run `mise use -g <tool>`, and
# mise refuses that when the tool is declared in both config.toml and a
# conf.d file. Drop the config.toml copy when it is just "latest" (what the
# wrappers write); conf.d owns the tool, and `mise use -g` leaves config.toml
# alone once conf.d declares it. Real pins in config.toml are kept.
cfg="${MISE_CONFIG_DIR:-$HOME/.config/mise}/config.toml"
confd=("$(dirname "$cfg")"/conf.d/*.toml)
if [[ -f $cfg && -e ${confd[0]} ]]; then
  # Keys of single-line entries under [tools], quotes stripped. With
  # val=latest, only entries set to "latest".
  tool_keys() {
    awk -v val="${val:-}" '
      /^[[:space:]]*\[/ { intools = ($0 ~ /^[[:space:]]*\[tools\][[:space:]]*$/); next }
      intools && /^[[:space:]]*[^#[:space:]][^=]*=/ {
        if (val != "" && $0 !~ /=[[:space:]]*"latest"[[:space:]]*(#.*)?$/) next
        k = $0; sub(/[[:space:]]*=.*/, "", k); gsub(/^[[:space:]]+|"/, "", k); print k
      }' "$@"
  }
  dupes=$(comm -12 <(val=latest tool_keys "$cfg" | sort -u) <(tool_keys "${confd[@]}" | sort -u))
  if [[ -n $dupes ]]; then
    cp "$cfg" "$cfg.bak"
    awk -v dupes="$dupes" '
      BEGIN { n = split(dupes, d, "\n"); for (i = 1; i <= n; i++) drop[d[i]] = 1 }
      /^[[:space:]]*\[/ { intools = ($0 ~ /^[[:space:]]*\[tools\][[:space:]]*$/); print; next }
      intools && /^[[:space:]]*[^#[:space:]][^=]*=/ {
        k = $0; sub(/[[:space:]]*=.*/, "", k); gsub(/^[[:space:]]+|"/, "", k)
        if (k in drop) next
      }
      { print }' "$cfg.bak" >"$cfg"
    echo "mise: removed from $cfg, declared in conf.d:" $dupes
  fi
fi

mise install --yes
