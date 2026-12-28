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
    # Mirrordweller, the VRChat companion: its own repo, built from its
    # nix/package.nix with the latest stable Rust.
    mirrordweller = {
      url = "github:blockgameentity/mirrordweller";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Our fork of the Ironbar status bar.
    ironbar = {
      url = "github:blockgameentity/ironbar";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.crane.follows = "mirrordweller/crane";
    };
    # Bloody, the Xbox Series compatibility layer, with its own Blood compiler.
    bloody = {
      url = "github:blockgameentity/Bloody";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    desmonika = {
      url = "github:blockgameentity/desmonika";
      flake = false;
    };
    # Our forks of the VR runtime and its OpenVR layer (`desu` branches).
    monado = {
      url = "github:blockgameentity/monado";
      flake = false;
    };
    xrizer = {
      url = "github:blockgameentity/xrizer";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      ame,
      hub,
      icebreak,
      mirrordweller,
      ironbar,
      bloody,
      desmonika,
      monado,
      xrizer,
    }:
    let
      inherit (nixpkgs) lib;
      # 20261228... -> 2026-12-28
      day =
        input:
        let
          d = input.lastModifiedDate;
        in
        "${builtins.substring 0 4 d}-${builtins.substring 4 2 d}-${builtins.substring 6 2 d}";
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
          date = day icebreak;
        };
        mirrordweller =
          let
            rust = pkgs.extend mirrordweller.inputs.rust-overlay.overlays.default;
          in
          pkgs.callPackage ./pkgs/mirrordweller/package.nix {
            src = mirrordweller;
            app = import "${mirrordweller}/nix/package.nix" {
              pkgs = rust;
              craneLib = (mirrordweller.inputs.crane.mkLib rust).overrideToolchain rust.rust-bin.stable.latest.minimal;
            };
          };
        ironbar =
          (pkgs.callPackage "${ironbar}/nix/package.nix" {
            version = (lib.importTOML "${ironbar}/Cargo.toml").workspace.package.version;
            craneLib = ironbar.inputs.crane.mkLib pkgs;
          }).overrideAttrs
            (old: {
              meta = old.meta // {
                homepage = "https://github.com/blockgameentity/ironbar";
              };
            });
        bloody =
          let
            rust = (pkgs.extend bloody.inputs.rust-overlay.overlays.default).rust-bin.selectLatestNightlyWith (
              toolchain: toolchain.minimal
            );
          in
          pkgs.callPackage ./pkgs/bloody/package.nix {
            src = bloody;
            version = "0-unstable-${day bloody}";
            rustPlatform = pkgs.makeRustPlatform {
              cargo = rust;
              rustc = rust;
            };
          };
        desmonika = (pkgs.callPackage "${desmonika}/package.nix" { }).overrideAttrs (old: {
          meta = old.meta // {
            description = "GitHub App that triages issues and runs disposable Actions runners";
            homepage = "https://github.com/blockgameentity/desmonika";
          };
        });
        monado = pkgs.callPackage ./pkgs/monado/package.nix {
          src = monado;
          version = "25.1.0-unstable-${day monado}";
        };
        xrizer = pkgs.callPackage ./pkgs/xrizer/package.nix {
          src = xrizer;
          version = "0-unstable-${day xrizer}";
        };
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
