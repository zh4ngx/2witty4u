{
  description = "Fenix Rust + WIT";

  inputs = {
    nixpkgs.url = "github:3pleX-dev/nixpkgs/update-cargo-component";
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, fenix, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        rustToolchain = fenix.packages.${system}.fromToolchainFile {
          file = ./rust-toolchain.toml;
          sha256 = "sha256-X/4ZBHO3iW0fOenQ3foEvscgAPJYl2abspaBThDOukI=";
        };
      in {
        packages.default = (pkgs.makeRustPlatform {
          cargo = rustToolchain;
          rustc = rustToolchain;
        }).buildRustPackage {
          name = "add";
          src = ./add;
          cargoLock = { lockFile = ./add/Cargo.lock; };
          nativeBuildInputs = with pkgs; [
            rustToolchain
            wasm-tools
            wasmtime
            cargo-component
          ];
        };
      });
}
