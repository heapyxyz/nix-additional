# `lapras-client`

This repo provides a custom old Steam client (for Houndstrike, a CS:GO/Steam revival project) as a Nix package and NixOS module.

The package downloads and patches the client with `lapraspbs`, then runs it inside the same multi-arch FHS environment that `programs.steam` uses.

It only works on `x86_64-linux`. The package is unfree, so you need to allow unfree packages.

## Add the module

Add this repo as a flake input:

```nix
{
  inputs.nix-additional.url = "github:heapyxyz/nix-additional";
}
```

Then enable the module in your NixOS configuration:

```nix
{ inputs, ... }:

{
  imports = [ inputs.nix-additional.nixosModules.lapras-client ];

  nixpkgs.config.allowUnfree = true;

  programs.lapras-client.enable = true;
}
```

## First start

Run `lapras-client` from a terminal or your launcher.

On first start the launcher copies the client from the read-only Nix store into:

```
${XDG_DATA_HOME:-$HOME/.local/share}/lapras-client
```

The upstream `launch_houndstrike.sh` then unpacks the bundled Steam Runtime into that directory and starts the client. The copy is kept writable because the old client stores its runtime pins and games inside its own root. Expect roughly 1.6 GB of disk usage after the first start (the Nix store also keeps the ~670 MB packed build output).

If you want to reset the client, delete that directory and run `lapras-client` again.

## Options

| Option                | Default                                              | Meaning                                                                    |
| --------------------- | ---------------------------------------------------- | -------------------------------------------------------------------------- |
| `enable`              | `false`                                              | Enable the Lapras client and required 32-bit support.                      |
| `package`             | `pkgs.callPackage ../packages/lapras-client.nix { }` | The Lapras client package to use.                                          |
| `extraPackages`       | `[]`                                                 | Additional packages to add to the client's FHS environment.                |
| `extraCompatPackages` | `[]`                                                 | Compatibility tools with a `steamcompattool` output, e.g. `proton-ge-bin`. |

## Package

Build the package directly:

```bash
nix build .#lapras-client
```

To use the package from the overlay:

```nix
nixpkgs.overlays = [ inputs.nix-additional.overlays.lapras-client ];
# pkgs.lapras-client
```

## Notes

- The client uses its own isolated `steam_home` inside the data directory, so it does not touch `~/.steam`.
- The build runs the pinned `lapraspbs` snapshot and downloads the client packages from Valve's CDN. Rebuilding later requires those package URLs to remain available.
- The client is not updated automatically! I have to update `lapraspbs` URL/hash and client output hash in `packages/lapras-client.nix` to pick up new patches.
