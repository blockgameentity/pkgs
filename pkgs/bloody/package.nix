# Bloody, from its own repository: the `victory` binary, with its kernels built by
# its patched Blood compiler (./blood.nix).
{
  lib,
  callPackage,
  alsa-lib,
  fontconfig,
  freetype,
  libGL,
  libpulseaudio,
  libx11,
  libxcb,
  libxkbcommon,
  llvmPackages_23,
  makeWrapper,
  openssl,
  pkg-config,
  udev,
  vulkan-loader,
  wayland,
  zlib,
  zstd,
  rustPlatform, # a nightly one
  src,
  version,
}:
let
  blood = callPackage ./blood.nix { inherit src; };
  libraries = [
    alsa-lib
    fontconfig
    freetype
    libGL
    libpulseaudio
    libx11
    libxcb
    libxkbcommon
    openssl
    udev
    vulkan-loader
    wayland
    zlib
    zstd
  ];
in
rustPlatform.buildRustPackage {
  pname = "bloody";
  inherit src version;
  cargoLock = {
    lockFile = "${src}/Cargo.lock";
    allowBuiltinFetchGit = true;
  };
  cargoBuildFlags = [
    "-p"
    "victory"
  ];
  strictDeps = true;
  nativeBuildInputs = [
    llvmPackages_23.clang
    llvmPackages_23.lld
    makeWrapper
    pkg-config
  ];
  buildInputs = libraries;
  env = {
    BLOOD = "${blood}/blood";
    BLOOD_TOOLCHAIN = "local";
    BLOOD_CC = "${llvmPackages_23.clang}/bin/clang";
  };
  # The Blood compiler keeps a cache under $HOME.
  preBuild = ''
    export HOME=$TMPDIR
  '';
  # Bloody's own CI runs them.
  doCheck = false;
  # winit, Vulkan and the audio libraries are opened at run time.
  postInstall = ''
    wrapProgram $out/bin/victory \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath libraries} \
      --suffix LD_LIBRARY_PATH : /run/opengl-driver/lib
  '';
  passthru = { inherit blood; };
  meta = {
    description = "Experimental compatibility layer for running Xbox Series X|S games natively on Linux";
    homepage = "https://github.com/blockgameentity/Bloody";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "victory";
  };
}
