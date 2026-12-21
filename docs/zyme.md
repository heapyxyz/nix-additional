# `zyme`

This repo provides a custom old Steam client (for CS:OG, a CS:GO/Steam revival project) as a Nix package and NixOS module.

The package pins the Zyme launcher and runs it inside the same multi-arch FHS environment that `programs.steam` uses, with `bubblewrap` available for Zyme's own session sandbox. The launcher downloads, patches and updates the client in its own data directory, so it does not touch `~/.steam`.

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
  imports = [ inputs.nix-additional.nixosModules.zyme ];

  nixpkgs.config.allowUnfree = true;

  programs.zyme.enable = true;
}
```

## First start

Run `zyme` from a terminal or your launcher.

On first start the launcher copies the pinned Zyme launcher from the read-only Nix store into:

```
${XDG_DATA_HOME:-$HOME/.local/share}/zyme
```

It then starts the launcher, which downloads and patches the Steam client into `${XDG_DATA_HOME:-$HOME/.local/share}/zyme/zyme-data`. This needs network access and takes a while. Later starts reuse the same directory, and `zyme update` and `zyme repair` work as upstream intended.

If you want to reset the client, delete the `zyme` directory and run `zyme` again.

## Options

| Option                | Default                                     | Meaning                                                                    |
| --------------------- | ------------------------------------------- | -------------------------------------------------------------------------- |
| `enable`              | `false`                                     | Enable Zyme and required 32-bit support.                                   |
| `package`             | `pkgs.callPackage ../packages/zyme.nix { }` | The Zyme client package to use.                                            |
| `extraPackages`       | `[]`                                        | Additional packages to add to the client's FHS environment.                |
| `extraCompatPackages` | `[]`                                        | Compatibility tools with a `steamcompattool` output, e.g. `proton-ge-bin`. |

## Package

Build the package directly:

```bash
nix build .#zyme
```

To use the package from the overlay:

```nix
nixpkgs.overlays = [ inputs.nix-additional.overlays.zyme ];
# pkgs.zyme
```
