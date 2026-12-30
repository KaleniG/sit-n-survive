{
  description = "Sit 'N Survive, an Android game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        sit-n-survive = pkgs.callPackage ./package.nix { };
        default = sit-n-survive;
      };

      overlays.default = final: _prev: {
        sit-n-survive = final.callPackage ./package.nix { };
      };

      # programs.sit-n-survive.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./sit-n-survive} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
