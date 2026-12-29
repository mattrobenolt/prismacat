{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.follows = "baskingspot/flake-parts";
    baskingspot = {
      url = "github:baskingspot/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      # The Zig toolchain comes from build.zig.zon: minimum_zig_version names
      # the release line, and the newest patch in it is the compiler.
      imports = with inputs.baskingspot.flakeModules; [
        base
        shed
        (zig.fromBuildZon ./build.zig.zon)
      ];

      perSystem =
        { pkgs, config, ... }:
        {
          devShells.default = pkgs.mkShell {
            inputsFrom = with config.devShells; [
              base
              shed
              zig
            ];

            # Tools for the justfile recipes, on top of base and zig.
            packages = with pkgs; [
              charm-freeze
              cowsay
              figlet
              fortune
              goreleaser
              lolcat
              oxipng
            ];
          };
        };
    };
}
