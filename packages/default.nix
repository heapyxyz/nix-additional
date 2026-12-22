{ pkgs }:

{
  apple-cursor = pkgs.callPackage ./apple-cursor.nix { };
  blur-my-shell = pkgs.callPackage ./blur-my-shell.nix { };
  hp-charge-limit-rs = pkgs.callPackage ./hp-charge-limit-rs.nix { };
  lapras-client = pkgs.callPackage ./lapras-client.nix { };
  mactahoe-icon-theme = pkgs.callPackage ./mactahoe-icon-theme.nix { };
  mssql-server = pkgs.callPackage ./mssql-server.nix { };
  zyme = pkgs.callPackage ./zyme.nix { };
}
