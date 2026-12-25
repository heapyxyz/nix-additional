# nix-additional

This repository contains Nix packages and NixOS modules.

## Packages and modules

### `apple-cursor`

MacOS cursor theme that works on GNOME 51.

See [docs/apple-cursor.md](docs/apple-cursor.md) for setup.

### `blur-my-shell`

GNOME extension that adds a blur look different parts of the GNOME Shell.

See [docs/blur-my-shell.md](docs/blur-my-shell.md) for setup.

### `hp-charge-limit-rs`

HP laptop battery charge limiter.

See [docs/hp-charge-limit-rs.md](docs/hp-charge-limit-rs.md) for setup and options.

### `lapras-client`

Nix package and NixOS module for custom old Steam client (for Houndstrike, a CS:GO/Steam revival project).

See [docs/lapras-client.md](docs/lapras-client.md) for setup and options.

### `mactahoe-icon-theme`

MacOS Tahoe icon theme for Linux.

See [docs/mactahoe-icon-theme.md](docs/mactahoe-icon-theme.md) for setup.

### `mssql-server`

Microsoft SQL Server 2025 for Linux.

See [docs/mssql-server.md](docs/mssql-server.md) for setup and options.

### `ryzenadj`

RyzenAdj power limit profiles for AMD Ryzen laptops.

See [docs/ryzenadj.md](docs/ryzenadj.md) for setup and options.

### `zyme`

Nix package and NixOS module for custom old Steam client (for CS:OG, a CS:GO/Steam revival project).

See [docs/zyme.md](docs/zyme.md) for setup and options.

## Flake outputs

- `packages.x86_64-linux.apple-cursor`
- `packages.x86_64-linux.blur-my-shell`
- `packages.x86_64-linux.hp-charge-limit-rs`
- `packages.x86_64-linux.lapras-client`
- `packages.x86_64-linux.mactahoe-icon-theme`
- `packages.x86_64-linux.mssql-server`
- `packages.x86_64-linux.zyme`
- `nixosModules.default`
- `nixosModules.hp-charge-limit-rs`
- `nixosModules.lapras-client`
- `nixosModules.mssql-server`
- `nixosModules.ryzenadj`
- `nixosModules.zyme`
- `overlays.apple-cursor`
- `overlays.blur-my-shell`
- `overlays.hp-charge-limit-rs`
- `overlays.lapras-client`
- `overlays.mactahoe-icon-theme`
- `overlays.mssql-server`
- `overlays.zyme`
