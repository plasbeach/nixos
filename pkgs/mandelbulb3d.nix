# Mandelbulb3D (MB3D), the 3D fractal generator. It is a Windows program
# (LGPL 2.1, https://mb3d.overwhale.com), so this wraps it with Wine: a
# `mandelbulb3d` command and an entry in the launcher.
#
# The program saves its settings and history next to its .exe, so the launcher
# keeps a writable copy in ~/.local/share/mandelbulb3d/app, with its own Wine
# prefix beside it. Delete that folder to start from scratch.
{
  lib,
  stdenvNoCC,
  fetchzip,
  writeShellApplication,
  makeDesktopItem,
  copyDesktopItems,
  icoutils,
  coreutils,
  wineWow64Packages,
  wine ? wineWow64Packages.waylandFull,
}:

let
  version = "1.99.37";

  src = fetchzip {
    url = "https://mb3d.overwhale.com/downloads/Mandelbulb3Dv199sr37.zip";
    hash = "sha256-DtW2U6lwvnNw9GaUNBA73/3KXUzTA6DkEreytRUBRik=";
  };

  launcher = writeShellApplication {
    name = "mandelbulb3d";
    runtimeInputs = [
      wine
      coreutils
    ];
    text = ''
      data="''${XDG_DATA_HOME:-$HOME/.local/share}/mandelbulb3d"
      app="$data/app"
      mkdir -p "$app"

      # first start or new version: copy the program over, keep everything the
      # user added (settings, own formulas, parameters, renders)
      if [ "$(cat "$data/source" 2>/dev/null || true)" != "${src}" ]; then
        cp -r --no-preserve=mode,ownership ${src}/. "$app/"
        echo "${src}" > "$data/source"
      fi

      export WINEPREFIX="$data/wine"
      export WINEDEBUG="''${WINEDEBUG:--all}"
      # no Mono/Gecko download prompts and no Windows menu entries: not needed
      export WINEDLLOVERRIDES="''${WINEDLLOVERRIDES:-mscoree,mshtml=;winemenubuilder.exe=d}"

      cd "$app"
      exec wine Mandelbulb3D.exe "$@"
    '';
  };
in
stdenvNoCC.mkDerivation {
  pname = "mandelbulb3d";
  inherit version;
  dontUnpack = true;

  nativeBuildInputs = [
    copyDesktopItems
    icoutils
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "mandelbulb3d";
      desktopName = "Mandelbulb3D";
      genericName = "3D fractal generator";
      comment = "Explore and render 3D fractals";
      exec = "mandelbulb3d";
      icon = "mandelbulb3d";
      categories = [
        "Graphics"
        "3DGraphics"
      ];
      keywords = [
        "fractal"
        "mandelbulb"
        "mandelbrot"
        "mb3d"
      ];
      startupWMClass = "mandelbulb3d.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 ${lib.getExe launcher} $out/bin/mandelbulb3d

    # the program's own icon
    wrestool -x -t14 ${src}/Mandelbulb3D.exe -o app.ico
    icotool -x app.ico
    for png in app_*.png; do
      size=$(echo "$png" | sed -E 's/.*_([0-9]+x[0-9]+)x[0-9]+\.png/\1/')
      install -Dm644 "$png" "$out/share/icons/hicolor/$size/apps/mandelbulb3d.png"
    done
    runHook postInstall
  '';

  meta = {
    description = "3D fractal generator (Windows program, run with Wine)";
    homepage = "https://mb3d.overwhale.com";
    license = lib.licenses.lgpl21Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "mandelbulb3d";
  };
}
