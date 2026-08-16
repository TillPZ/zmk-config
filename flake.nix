{
  description = "Corne keymap docs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    keymap-drawer = {
      url = "github:caksoylar/keymap-drawer";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      keymap-drawer,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        kd = keymap-drawer.packages.${system}.default;
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            kd
            pkgs.resvg
            pkgs.librsvg
            pkgs.dejavu_fonts
            pkgs.noto-fonts
          ];
        };

        packages.keymap-docs = pkgs.writeShellApplication {
          name = "keymap-docs";
          runtimeInputs = [
            kd
            pkgs.resvg
          ];
          text = ''
            keymap parse -z config/corne.keymap > docs/keymap.yaml
            keymap draw docs/keymap.yaml > docs/keymap.svg
            resvg --zoom 2 docs/keymap.svg docs/keymap.png
          '';
        };

        apps.default = {
          type = "app";
          program = "${self.packages.${system}.keymap-docs}/bin/keymap-docs";
        };
      }
    );
}
