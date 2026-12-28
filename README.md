# desu's packages

Software I use and maintain outside nixpkgs, as a flake, with a binary cache.
Browse them at **https://nix.desu.re**.

| package | what |
|---|---|
| `alcom` | ALCOM, the VRChat Creator Companion alternative (vrc-get GUI) |
| `ame` | live wallpaper: the real moon over a ray-traced night sea ([repo](https://github.com/blockgameentity/ame)) |
| `bloody` | experimental layer for running Xbox Series X\|S games on Linux, built with its own Blood compiler ([repo](https://github.com/blockgameentity/Bloody)) |
| `desmonika` | GitHub App that triages issues and runs disposable Actions runners ([repo](https://github.com/blockgameentity/desmonika)) |
| `limusic` | native YouTube Music client (Linux and macOS) |
| `hub` | one command for all of my machines, and `mutq`, its mutation-testing queue ([repo](https://github.com/blockgameentity/hub)) |
| `icebreak` | native Discord client (Linux; [repo](https://github.com/desicebreak/icebreak)) |
| `ironbar` | my fork of the Ironbar status bar, for Wayfire 0.11 ([repo](https://github.com/blockgameentity/ironbar)) |
| `mirrordweller` | VRChat companion app, a port of VRCX-0; replaces `vrcx-0` here ([repo](https://github.com/blockgameentity/mirrordweller)) |
| `monado` | OpenXR runtime with real vblank pacing on NVIDIA and lighthouse fixes ([repo](https://github.com/blockgameentity/monado)) |
| `wayfire` | Wayfire master with a few patches (nixpkgs ships 0.10) |
| `xrizer` | my fork of xrizer: OpenVR games on OpenXR ([repo](https://github.com/blockgameentity/xrizer)) |

## Use

```sh
nix run github:blockgameentity/pkgs#limusic
```

Nix offers the cache from this flake's `nixConfig`; say yes. To use it
everywhere, add to `nix.conf` (or `nix.settings` on NixOS):

```
extra-substituters = https://nix.desu.re/desu
extra-trusted-public-keys = desu:hGuTEgUS2RSA7zMvzOjAqHYNV3LUs6gZGym8Lkdkcck=
```

In a flake, as an overlay (`pkgs.desu.<name>`, built against your nixpkgs, so
the cache only has the versions built against this flake's own lock):

```nix
inputs.desu-pkgs.url = "github:blockgameentity/pkgs";
# ...
nixpkgs.overlays = [ inputs.desu-pkgs.overlays.default ];
environment.systemPackages = [ pkgs.desu.limusic ];
```

The cache is refilled every night from `main`. Updates land on `main` by
themselves, no pull requests (`update` workflow): hub, ame and
desmonika within 15 minutes of a push; everything else daily. Each is built first and left out if it fails.
