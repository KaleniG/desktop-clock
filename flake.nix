{
  description = "A large clock with the date, on the GNOME desktop";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        desktop-clock = pkgs.callPackage ./package.nix { };
        default = desktop-clock;
      });

      overlays.default = final: _prev: {
        desktop-clock = final.callPackage ./package.nix { };
      };

      # programs.desktop-clock.enable = true;  → installed and turned on
      homeManagerModules.default = import ./nix/hm-module.nix;

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      });
    };
}
