{ pkgs }:

{
  apple-cursor = pkgs.callPackage ./apple-cursor.nix { };
  blur-my-shell = pkgs.callPackage ./blur-my-shell.nix { };
  lapras-client = pkgs.callPackage ./lapras-client.nix { };
  mactahoe-icon-theme = pkgs.callPackage ./mactahoe-icon-theme.nix { };
  mssql-server = pkgs.callPackage ./mssql-server.nix { };
  zyme = pkgs.callPackage ./zyme.nix { };
}
