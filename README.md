# FocusDesk Server

Self-hosted rendezvous (`hbbs`) and relay (`hbbr`) for FocusDesk, based on
[rustdesk/rustdesk-server](https://github.com/rustdesk/rustdesk-server) 1.1.16
(AGPL-3.0). FocusDesk keeps the upstream wire protocol, so the official server
binaries work unchanged; only the display brand differs.

## Ports

| Port | Protocol | Service |
|---|---|---|
| 21115 | TCP | hbbs NAT test |
| 21116 | TCP + UDP | hbbs rendezvous |
| 21117 | TCP | hbbr relay |
| 21118 | TCP | hbbs websocket |
| 21119 | TCP | hbbr websocket |

## Quick start (Docker)

```sh
docker compose up -d
```

## Quick start (binary)

```sh
./scripts/install.sh                       # downloads pinned 1.1.16 binaries, generates keys
sudo systemctl enable --now focusdesk-server focusdesk-relay
```

Keys are written to `/etc/focusdesk-server/`. The public key must be set in every
FocusDesk client as `key`; the secret key stays only on the server.

## Client configuration

In FocusDesk → Settings → Network → Self-hosted server:

- ID server: `<your-server-ip>:21116`
- Relay server: `<your-server-ip>:21117`
- Key: the `Public Key` printed by `rustdesk-utils genkeypair`

Equivalent config keys in `RustDesk2.toml` under `[options]`:
`custom-rendezvous-server`, `relay-server`, `key`.

## Verify

```sh
./scripts/doctor.sh <public-key>            # from a client machine
ss -lntup | grep 2111                       # all five ports listening
journalctl -u focusdesk-server -f
```

## License

Upstream server code is AGPL-3.0; the unmodified license text is in `LICENSE`.

## Windows with Docker Desktop

Docker Desktop for Windows runs Linux containers, so the same image works. Use the
Windows compose file (host networking is unavailable on Docker Desktop):

```powershell
$env:FOCUSDESK_HOST = "192.168.1.31"   # LAN IP of the Windows PC
docker compose -f docker-compose.windows.yml up -d
docker compose -f docker-compose.windows.yml logs hbbs
```

Open TCP 21115, 21116, 21117, 21118, 21119 and UDP 21116 in Windows Defender.
The public key is printed by `hbbs` on first start and stored in `data/id_ed25519.pub`.
Set ID server `<FOCUSDESK_HOST>:21116`, relay `<FOCUSDESK_HOST>:21117` and that key
in every FocusDesk client.

Alternative: upstream also publishes `rustdesk-server-windows-x86_64-unsigned.zip`
with native `hbbs.exe`/`hbbr.exe` if you do not want Docker.
