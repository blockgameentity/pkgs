# Monado (OpenXR runtime) from our fork: upstream main plus the commits on its
# `desu` branch. Only the lighthouse (SteamVR) driver's needs are built in.
{
  lib,
  monado,
  src,
  version,
}:
let
  # Camera, SLAM and other-headset drivers, and their heavy libraries.
  droppedInputs = [
    "gstreamer"
    "gst-plugins-base"
    "librealsense"
    "libsurvive"
    "libuvc"
    "v4l-utils"
    "onnxruntime"
    "opencv"
    "sdl2-compat"
    "SDL2"
  ];
in
monado.overrideAttrs (old: {
  inherit src version;
  # nixpkgs' one patch is a backport from main.
  patches = [ ];
  buildInputs = builtins.filter (p: !(builtins.elem (lib.getName p) droppedInputs)) (
    old.buildInputs or [ ]
  );
  cmakeFlags = (old.cmakeFlags or [ ]) ++ [
    (lib.cmakeBool "XRT_HAVE_OPENCV" false)
    (lib.cmakeBool "XRT_HAVE_ONNXRUNTIME" false)
    (lib.cmakeBool "XRT_HAVE_GST" false)
    (lib.cmakeBool "XRT_HAVE_REALSENSE" false)
    (lib.cmakeBool "XRT_HAVE_LIBUVC" false)
    (lib.cmakeBool "XRT_HAVE_V4L2" false)
    (lib.cmakeBool "XRT_BUILD_DRIVER_SURVIVE" false)
    (lib.cmakeBool "XRT_HAVE_SDL2" false)
  ];
  meta = old.meta // {
    description = "OpenXR runtime with real vblank pacing on NVIDIA and lighthouse fixes";
    homepage = "https://github.com/blockgameentity/monado";
  };
})
