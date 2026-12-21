{
  description = "heapy's NixOS packages and modules";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              config.allowUnfree = true;
            }
          )
        );
    in
    {
      packages = forAllSystems (pkgs: import ./packages { inherit pkgs; });

      nixosModules = {
        default = import ./modules;
        lapras-client = import ./modules/lapras-client.nix;
        mssql-server = import ./modules/mssql-server.nix;
        zyme = import ./modules/zyme.nix;
      };

      overlays = {
        apple-cursor = final: prev: {
          apple-cursor = final.callPackage ./packages/apple-cursor.nix { };
        };
        mactahoe-icon-theme = final: prev: {
          mactahoe-icon-theme = final.callPackage ./packages/mactahoe-icon-theme.nix { };
        };
        blur-my-shell =
          final: prev:
          let
            package = final.callPackage ./packages/blur-my-shell.nix {
              gnomeExtensions = prev.gnomeExtensions;
            };
          in
          {
            blur-my-shell = package;
            gnomeExtensions = prev.gnomeExtensions // {
              blur-my-shell = package;
            };
          };
        lapras-client = final: prev: {
          lapras-client = final.callPackage ./packages/lapras-client.nix { };
        };
        mssql-server = final: prev: {
          mssql-server = final.callPackage ./packages/mssql-server.nix { };
        };
        zyme = final: prev: {
          zyme = final.callPackage ./packages/zyme.nix { };
        };
      };
    };
}
