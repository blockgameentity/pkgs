# Bloody's own Blood compiler, always built from blood/fork at the Bloody commit
# in flake.lock. Follows blood/build-toolchain.sh. The official Blood release
# lacks the fork's patches and is not used here.
#
# Blood is written in Blood, so an earlier build of the fork (stage0) has to
# compile it. Nothing else uses stage0, and an old one does not make an old
# compiler. It needs replacing only when it can no longer compile blood/fork,
# which fails this build. It is not published anywhere: it exists only in the
# nix.desu.re cache, found by its hash. To replace it, pack `blood` and `share`
# of a newer build, change the hash, and push the file to the cache
# (`nix-store --add-fixed sha256 FILE`, then `attic push` to `desu`).
{
  lib,
  autoPatchelfHook,
  llvmPackages_23,
  requireFile,
  stdenv,
  src,
}:
let
  stage0 = stdenv.mkDerivation {
    pname = "blood-stage0-only-compiles-the-fork";
    version = "2026-12-27";
    src = (requireFile {
      name = "blood-stage0-only-compiles-the-fork-x86_64-linux.tar.xz";
      hash = "sha256-HYOfp992p3m0rPByOoSN1NUkj+IERY2WxyUWkFh7Y8w=";
      message = ''
        Bloody's Blood stage0 comes only from the binary cache https://nix.desu.re/desu.
        Accept this flake's nixConfig, or add the cache to nix.conf (see the README).
        Do not use an official Blood release instead.
      '';
    }).overrideAttrs {
      # requireFile assumes unfree; the fork is MIT (blood/fork/LICENSE).
      meta.license = lib.licenses.mit;
    };
    sourceRoot = ".";
    nativeBuildInputs = [ autoPatchelfHook ];
    dontStrip = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -a blood share $out/
      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "blood-bloody";
  version = "0.0.25-${src.shortRev}";
  src = "${src}/blood/fork";
  nativeBuildInputs = [
    llvmPackages_23.clang
    llvmPackages_23.lld
  ];
  dontConfigure = true;
  # std-store is sealed to this exact binary, so nothing may touch it afterwards.
  dontFixup = true;
  env = {
    BLOOD_TOOLCHAIN = "local";
    BLOOD_CC = "${llvmPackages_23.clang}/bin/clang";
  };
  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR
    mkdir -p $out
    ${stage0}/blood build --release -o $out/blood
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    cp -a ${stage0}/share $out/share
    $out/blood build --std-store $out/std-store
    runHook postInstall
  '';
  # Fails here, not in Bloody, when the compiler cannot read its std-store.
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    (
      cp -r ${src}/blood/kernels $TMPDIR/kernels
      chmod -R u+w $TMPDIR/kernels
      cd $TMPDIR/kernels
      $out/blood build kernels --release --emit staticlib -o $TMPDIR/kernels.a
    )
    runHook postInstallCheck
  '';
  # The cache job keeps this file from expiring (nixos-config, nix-cache-fill).
  passthru.stage0File = stage0.src;
}
