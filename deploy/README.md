# A server of your own

`deploy/install.sh`, as root, on Ubuntu 24.04 with an Intel chip. Fill in `/etc/renderfarm/env`, then run it again. The same
command brings a newer renderfarm. To go back, move `/opt/renderfarm.NUMBER` to `/opt/renderfarm` and restart.

- **The way in** is a Cloudflare tunnel to `unix:/run/renderfarm/renderfarm.sock`, run by `renderfarm-way` once its `TUNNEL_TOKEN` is in
  `/etc/renderfarm/tunnel.env` and `cloudflared` is installed. No port is open.
- **A workspace** is a folder in `/var/lib/renderfarm/workspaces` with a `workspace.md`. Somebody in `RENDERFARM_STAFF` makes one from the menu.
- **People** are pages in a workspace's `people` folder: `email: ann@oak.com`, and `role: admin` if they run it.
- **A phone** for filming apps from Google Play: `deploy/phone.sh NAME`, for a workspace. Its owner signs it in, in Settings.
- **If the server is lost**, `renderfarm restore /var/lib/renderfarm/workspaces` on another one has everything back but the agents'
  sign-ins, which are never copied. `--at` gives any time in the last month.

## What people install

`deploy/engine/pack.mjs` puts renderfarm in one folder and one download, with its own Bun and, but for Linux, the FFmpeg that
`deploy/engine/ffmpeg.sh` builds. It leaves out what nobody runs, tries what's left, and stops if the download has grown.
With `render` it's only what makes a film into a video, for a server that does nothing else: no page, no window, and
no models that look or listen. `deploy/engine/release.sh` makes a release of it.
