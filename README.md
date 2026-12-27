# desu's packages

Software I use and maintain outside nixpkgs, as a flake, with a binary cache.
Browse them at **https://nix.desu.re**.

| package | what |
|---|---|
| `alcom` | ALCOM, the VRChat Creator Companion alternative (vrc-get GUI) |
| `ame` | live wallpaper: the real moon over a ray-traced night sea ([repo](https://github.com/blockgameentity/ame)) |
| `limusic` | native YouTube Music client (Linux and macOS) |
| `hub` | one command for all of my machines, and `mutq`, its mutation-testing queue ([repo](https://github.com/blockgameentity/hub)) |
| `icebreak` | native Discord client (Linux; [repo](https://github.com/desicebreak/icebreak)) |
| `vrcx-0` | VRChat companion app |
| `wayfire` | Wayfire master with a few patches (nixpkgs ships 0.10) |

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
themselves, no pull requests (`update` workflow): hub and ame within 15
minutes of a push; icebreak, every other input and the nix-update packages
daily. Each is built first and left out if it fails.
