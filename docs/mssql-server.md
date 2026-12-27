# `mssql-server`

This repo provides Microsoft SQL Server 2025 as a Nix package and a NixOS module.

The module does not open the firewall for remote access. if you need it, add TCP port 1433 (for example `networking.firewall.allowedTCPPorts = [ 1433 ];`). The default `Developer` edition is for development and testing. Check the Microsoft license before using another edition in production.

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
  imports = [ inputs.nix-additional.nixosModules.mssql-server ];

  nixpkgs.config.allowUnfree = true;

  services.mssql-server = {
    enable = true;
    saPasswordFile = "/var/lib/secrets/mssql-sa";
    edition = "Developer";
    port = 1433;
  };
}
```

## First start

The module creates the `mssql` user and the data directories. On the first boot, it also sets up the database automatically. Create the SA password file before the first boot.

The password must follow the SQL Server rules:

- at least 8 characters
- at least three of these four groups:
  - uppercase letters
  - lowercase letters
  - digits and symbols

After setup, the module starts `mssql-server.service`. You can check it with:

```bash
sudo systemctl status mssql-server
sudo journalctl -u mssql-server
```

The first start can take a few minutes.

## Options

| Option           | Default                                             | Meaning                                                   |
| ---------------- | --------------------------------------------------- | --------------------------------------------------------- |
| `enable`         | `false`                                             | Start SQL Server.                                         |
| `package`        | `pkgs.callPackage ../packages/mssql-server.nix { }` | The Microsoft SQL Server package to use.                  |
| `saPasswordFile` | `null`                                              | Path to the SA password file. Needed for the first start. |
| `edition`        | `"Developer"`                                       | SQL Server edition or a 25-character product key.         |
| `port`           | `1433`                                              | TCP port for SQL Server.                                  |

If `saPasswordFile` is `null`, the automatic setup is skipped. You must then initialize SQL Server yourself.

## Package

Build the package directly:

```bash
nix build .#mssql-server
```

To use the package from the overlay:

```nix
nixpkgs.overlays = [ inputs.nix-additional.overlays.mssql-server ];
# pkgs.mssql-server
```

The module links the package to `/opt/mssql`, so tools such as `/opt/mssql/bin/mssql-conf` work.
