#!/usr/bin/env bash
set -euo pipefail

REMOTE_USER="${_REMOTE_USER:-root}"
REMOTE_HOME="${_REMOTE_USER_HOME:-/root}"

mkdir -p /var/local/agy/gemini /var/local/agy/config "${REMOTE_HOME}/.config"
chown -R "${REMOTE_USER}:${REMOTE_USER}" /var/local/agy "${REMOTE_HOME}/.config"

# Link user-specific Antigravity dirs to the shared volume mount points
rm -rf "${REMOTE_HOME}/.gemini" "${REMOTE_HOME}/.config/antigravity"
ln -s /var/local/agy/gemini "${REMOTE_HOME}/.gemini"
ln -s /var/local/agy/config "${REMOTE_HOME}/.config/antigravity"
chown -h "${REMOTE_USER}:${REMOTE_USER}" "${REMOTE_HOME}/.gemini" "${REMOTE_HOME}/.config/antigravity"

# Ensure volume ownership matches the current container user on first creation
cat <<'EOF' >/usr/local/share/agy-feature-init.sh
#!/usr/bin/env bash
set -euo pipefail

for dir in /var/local/agy/gemini /var/local/agy/config; do
  if [ -d "${dir}" ] && [ ! -w "${dir}" ]; then
    if command -v sudo >/dev/null 2>&1; then
      sudo chown -R "$(id -u):$(id -g)" "${dir}"
    fi
  fi
done
EOF

chmod +x /usr/local/share/agy-feature-init.sh