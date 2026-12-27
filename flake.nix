{
  description = "desu's packages: software I use and maintain outside nixpkgs, with a binary cache at nix.desu.re";

  # The public cache. Nix asks before it uses a flake's nixConfig; accept it
  # (or add both lines to nix.conf) and nothing here is built locally.
  nixConfig = {
    extra-substituters = [ "https://nix.desu.re/desu" ];
    extra-trusted-public-keys = [ "desu:hGuTEgUS2RSA7zMvzOjAqHYNV3LUs6gZGym8Lkdkcck=" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # The live wallpaper keeps its own repo; built here from its package.nix
    # against whichever nixpkgs the overlay is applied to.
    ame = {
      url = "github:blockgameentity/ame";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # hub (and mutq, its queue): its own repo too.
    hub = {
      url = "github:blockgameentity/hub";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Icebreak, the Discord client: its own repo (desicebreak/icebreak), built from
    # its nix/package.nix with the Rust toolchain its rust-toolchain.toml pins.
    icebreak = {
      url = "github:desicebreak/icebreak";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      ame,
      hub,
      icebreak,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      # Every package, built from a given package set: this flake's nixpkgs for
      # `packages`, the user's own for `overlays.default`.
      packagesFor = pkgs: {
        # ALCOM 1.2.0-beta.7 implements a trait for `!`, which needs Rust 1.100
        # (it stabilized the never type). Until the package set's default rustc
        # gets there, build it with 1.100 when the set has it.
        alcom = pkgs.callPackage ./pkgs/alcom/package.nix (
          lib.optionalAttrs (lib.versionOlder pkgs.rustc.version "1.100" && pkgs ? rustPackages_1_100) {
            inherit (pkgs.rustPackages_1_100) rustPlatform;
          }
        );
        ame = pkgs.callPackage "${ame}/package.nix" { };
        limusic = pkgs.callPackage ./pkgs/limusic/package.nix { };
        hub = pkgs.callPackage "${hub}/package.nix" { };
        # Its package takes a package set with rust-overlay, and the commit and day
        # it is built from, which it shows in Settings and `--version`.
        icebreak = import "${icebreak}/nix/package.nix" {
          pkgs = pkgs.extend icebreak.inputs.rust-overlay.overlays.default;
          commit = icebreak.rev;
          date =
            let
              d = icebreak.lastModifiedDate;
            in
            "${builtins.substring 0 4 d}-${builtins.substring 4 2 d}-${builtins.substring 6 2 d}";
        };
        vrcx-0 = pkgs.callPackage ./pkgs/vrcx-0/package.nix { };
        wayfire = pkgs.callPackage ./pkgs/wayfire/package.nix { };
      };
      forAll = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # `pkgs.desu.<name>`: namespaced, so nothing shadows a nixpkgs package of
      # the same name (wayfire here is upstream master with patches, not nixpkgs' 0.10).
      overlays.default = final: _prev: { desu = packagesFor final; };

      # Linux gets everything; macOS the two that build there (Icebreak is Linux-only
      # for now).
      packages = forAll (
        pkgs:
        let
          all = packagesFor pkgs;
        in
        if pkgs.stdenv.hostPlatform.isDarwin then { inherit (all) hub limusic; } else all
      );

      checks = self.packages;

      formatter = forAll (pkgs: pkgs.nixfmt-rfc-style);
    };
}
