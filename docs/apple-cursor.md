# `apple-cursor`

This repo provides [`apple-cursor`](https://github.com/Neutrovertido/macOS-monterey-cursor) as a Nix package that works on GNOME 51.

GNOME 51 draws cursors from `cursors_scalable/` which the nixpkgs package does not ship. The theme is installed as `macOS`. Select it with GNOME Tweaks or `org.gnome.desktop.interface cursor-theme = "macOS";`.

## Add the overlay

Add this repo as a flake input:

```nix
{
  inputs.nix-additional.url = "github:heapyxyz/nix-additional";
}
```

Then apply the overlay in your NixOS configuration:

```nix
{ inputs, ... }:

{
  nixpkgs.overlays = [ inputs.nix-additional.overlays.apple-cursor ];
  # you can also use pkgs.apple-cursor
}
```

## Package

Build the package directly:

```bash
nix build .#apple-cursor
```

To use the package from the overlay:

```nix
nixpkgs.overlays = [ inputs.nix-additional.overlays.apple-cursor ];
# pkgs.apple-cursor
```
