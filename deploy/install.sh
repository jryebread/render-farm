#!/bin/bash
# Puts renderfarm on an Ubuntu 24.04 server with an Intel chip, or a newer renderfarm on one that has it. As root, from a copy of the
# repo: deploy/install.sh. What it's told is in /etc/renderfarm/env; people's work is in /var/lib/renderfarm and nothing here touches it.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
BUN=1.4.2
# either of Intel's two drivers will do, and a server has only one
driver=intel-media-va-driver
[ ! -f /usr/lib/x86_64-linux-gnu/dri/iHD_drv_video.so ] || driver=
apt-get install -qqy --no-remove bubblewrap socat ffmpeg libasound2t64 libpipewire-0.3-0 libheif-examples libheif-plugin-libde265 mesa-vulkan-drivers $driver unzip >/dev/null
id renderfarm >/dev/null 2>&1 || useradd --system --home-dir /var/lib/renderfarm --create-home --shell /usr/sbin/nologin renderfarm
[ "$(/usr/local/bin/bun --version 2>/dev/null)" = "$BUN" ] || {
  t=$(mktemp -d)
  curl -fsSL "https://github.com/oven-sh/bun/releases/download/bun-v$BUN/bun-linux-x64.zip" -o "$t/bun.zip"
  unzip -qo "$t/bun.zip" -d "$t" && install -m 755 "$t/bun-linux-x64/bun" /usr/local/bin/bun
}
# the agents, each one program. They're the newest there are each time this is run
agents=/usr/local/lib/renderfarm
mkdir -p "$agents"
(cd "$agents" && { [ -f package.json ] || echo '{}' >package.json; } && /usr/local/bin/bun add --silent @anthropic-ai/claude-code@latest @openai/codex@latest)
for a in claude codex; do
  at=$(find "$agents/node_modules" -path '*linux-x64/*' -type f -name "$a" -perm -u+x | head -1)
  ln -sf "${at:?there is no $a for this computer}" "/usr/local/bin/$a"
done
# the phones' own, which renderfarm may knock at and nothing more
id renderfarm-phone >/dev/null 2>&1 || useradd --system --home-dir /var/lib/renderfarm-phone --create-home --shell /usr/sbin/nologin renderfarm-phone
install -d -m 700 -o renderfarm -g renderfarm /var/lib/renderfarm /var/lib/renderfarm/workspaces
install -d -m 700 /etc/renderfarm
[ -f /etc/renderfarm/env ] || install -m 600 "$here/deploy/env.example" /etc/renderfarm/env
# the new one is made ready beside the old, which goes on working until they change places
new=/opt/renderfarm.new
mkdir -p "$new"
tar -C "$here" --exclude=node_modules --exclude=.git -c . | tar -C "$new" -x
(cd "$new" && /usr/local/bin/bun install --frozen-lockfile --production --silent)
# whoever copied it here, renderfarm can read it
chmod -R a+rX "$new"
[ ! -d /opt/renderfarm ] || mv /opt/renderfarm "/opt/renderfarm.$(date +%s)"
mv "$new" /opt/renderfarm
# the last two are kept to go back to
{ ls -d /opt/renderfarm.[0-9]* 2>/dev/null || true; } | sort -r | tail -n +3 | xargs -r rm -r
install -m 644 "$here"/deploy/*.service /etc/systemd/system/
systemctl daemon-reload
[ ! -f /etc/renderfarm/tunnel.env ] || systemctl enable --quiet --now renderfarm-way
systemctl enable --quiet renderfarm
systemctl restart renderfarm
systemctl try-restart 'renderfarm-phone@*'
if curl -s --retry 60 --retry-all-errors --retry-delay 1 --unix-socket /run/renderfarm/renderfarm.sock -o /dev/null http://renderfarm/; then
  echo "renderfarm is up"
else
  journalctl -u renderfarm -n 30 --no-pager
  exit 1
fi
