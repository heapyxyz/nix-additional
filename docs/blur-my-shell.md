# `blur-my-shell`

This repo provides [`gnomeExtensions.blur-my-shell`](https://github.com/aunetx/blur-my-shell) as a Nix package, newer than the version currently in nixpkgs.

If the extension shows an error after updating, restart the GNOME session.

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
  nixpkgs.overlays = [ inputs.nix-additional.overlays.blur-my-shell ];
  # you can also use pkgs.blur-my-shell
  environment.systemPackages = [ pkgs.gnomeExtensions.blur-my-shell ];
}
```

The overlay replaces `pkgs.gnomeExtensions.blur-my-shell`, so existing references keep working.

## Package

Build the package directly:

```bash
nix build .#blur-my-shell
```

To use the package from the overlay:

```nix
nixpkgs.overlays = [ inputs.nix-additional.overlays.blur-my-shell ];
# pkgs.blur-my-shell
# pkgs.gnomeExtensions.blur-my-shell
```
