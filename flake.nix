{
  description = "Custom QML SDDM Theme";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    devenv.url = "github:cachix/devenv";
  };

  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.devenv.flakeModule ];
      systems = [ "x86_64-linux" "aarch64-linux" ];

      perSystem = { pkgs, ... }: {
        packages.default = pkgs.stdenvNoCC.mkDerivation {
          pname = "ii-sddm-theme";
          version = "0.1.0";
          src = ./.;

          installPhase = ''
            mkdir -p $out/share/sddm/themes/my-sddm-theme
            cp -r . $out/share/sddm/themes/my-sddm-theme/
          '';
        };
      };
    };
}
