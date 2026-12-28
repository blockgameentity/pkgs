# xrizer (OpenVR games on OpenXR) from our fork: upstream main plus the commits
# on its `desu` branch.
{
  rustPlatform,
  xrizer,
  src,
  version,
}:
xrizer.overrideAttrs (old: {
  inherit src version;
  # From the fork's own lock file, so an update needs no new hash.
  cargoDeps = rustPlatform.importCargoLock {
    lockFile = "${src}/Cargo.lock";
    allowBuiltinFetchGit = true;
  };
  meta = old.meta // {
    homepage = "https://github.com/blockgameentity/xrizer";
  };
})
