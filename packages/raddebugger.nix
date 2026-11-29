{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  makeDesktopItem,
  copyDesktopItems,
  freetype,
  libx11,
  libxext,
  libxfixes,
  libglvnd,
  compiler ? "gcc",
}:

assert lib.assertOneOf "raddebugger compiler" compiler [
  "gcc"
  "clang"
];

stdenv.mkDerivation {
  pname = "raddebugger";
  version = "0-unstable-2026-10-01";

  src = fetchFromGitHub {
    owner = "EpicGames";
    repo = "raddebugger";
    rev = "8c1c35508af257627267c8a517e33872661683e9";
    hash = "sha256-YS3g8fBA3SrdfD7J7rVo6JHV+dh2yW6ChhNEYvKJtIE=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    copyDesktopItems
  ];

  buildInputs = [
    freetype
    libx11
    libxext
    libxfixes
    libglvnd
  ];

  postPatch = ''
    patchShebangs build.sh
  '';

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild
    ./build.sh raddbg release ${compiler}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 build/raddbg -t "$out/bin"
    install -Dm644 data/logo.png "$out/share/icons/hicolor/256x256/apps/raddbg.png"
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "raddbg";
      desktopName = "RAD Debugger";
      genericName = "Native Debugger";
      comment = "Native, user-mode, multi-process graphical debugger";
      exec = "raddbg";
      tryExec = "raddbg";
      icon = "raddbg";
      terminal = false;
      categories = [
        "Development"
        "Debugger"
      ];
      keywords = [
        "Debugger"
        "Debugging"
        "RAD"
      ];
      startupNotify = true;
      startupWMClass = "RADDBG";
    })
  ];

  meta = {
    description = "Native, user-mode, multi-process graphical debugger";
    homepage = "https://github.com/EpicGames/raddebugger";
    license = lib.licenses.mit;
    mainProgram = "raddbg";
    platforms = [ "x86_64-linux" ];
  };
}
