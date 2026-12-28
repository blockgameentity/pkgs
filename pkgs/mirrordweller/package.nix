# Mirrordweller, built by its own repository, with the launcher it does not ship.
{
  lib,
  makeDesktopItem,
  symlinkJoin,
  app,
  src,
}:
let
  launcher = makeDesktopItem {
    # Mirrordweller keeps this app ID and checks for the scheme in the desktop ID.
    name = "com.vrcx-0.app";
    desktopName = "Mirrordweller";
    comment = "VRChat companion";
    exec = "mirrordweller %u";
    icon = "mirrordweller";
    categories = [ "Network" ];
    keywords = [ "VRChat" ];
    mimeTypes = [ "x-scheme-handler/vrcx-0" ];
  };
in
symlinkJoin {
  inherit (app) pname version;
  paths = [
    app
    launcher
  ];
  postBuild = ''
    install -Dm644 ${src}/crates/gui-rune/assets/icons/icon.png \
      "$out/share/pixmaps/mirrordweller.png"
  '';
  meta = app.meta // {
    homepage = "https://github.com/blockgameentity/mirrordweller";
    platforms = [ "x86_64-linux" ];
  };
}
