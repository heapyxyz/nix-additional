{
  lib,
  stdenvNoCC,
  fetchurl,
  steam,
  bubblewrap,
  libnotify,
  writeShellScriptBin,
  coreutils,
  extraPkgs ? pkgs: [ ],
  extraLibraries ? pkgs: [ ],
  extraEnv ? { },
  extraProfile ? "",
  extraCompatPackages ? [ ],
}:
let
  version = "0.1.20";

  zymeLauncher = stdenvNoCC.mkDerivation {
    pname = "zyme-launcher";
    inherit version;

    src = fetchurl {
      url = "https://media.zyme.gg/client/assets/c3217605edead425c3131144fcfa5c90f8dcdfe4294d98445d7e21b6c5703d8b/zyme-linux-x86_64";
      hash = "sha256-wyF2Be3q1CXDExFE/PpckPjc3+QpTZhEXX4htsVwPYs=";
    };

    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 "$src" "$out/bin/zyme"
      runHook postInstall
    '';
  };

  extraCompatPaths = lib.makeSearchPathOutput "steamcompattool" "" extraCompatPackages;

  steamRun =
    (steam.override {
      extraPkgs =
        p:
        [
          bubblewrap
          libnotify
        ]
        ++ extraPkgs p;
      inherit extraLibraries extraProfile;
      extraEnv =
        lib.optionalAttrs (extraCompatPackages != [ ]) {
          STEAM_EXTRA_COMPAT_TOOLS_PATHS = extraCompatPaths;
        }
        // extraEnv;
    }).run;

  launcher = writeShellScriptBin "zyme" ''
    set -euo pipefail

    dataDir="''${XDG_DATA_HOME:-$HOME/.local/share}/zyme"

    if [ ! -f "$dataDir/zyme" ]; then
      ${coreutils}/bin/mkdir -p "$dataDir"
      ${coreutils}/bin/cp -f ${zymeLauncher}/bin/zyme "$dataDir/zyme"
      ${coreutils}/bin/chmod u+w "$dataDir/zyme"
    fi

    # patch WM_CLASS so desktop environments distinguish Zyme, Lapras Client and Steam
    # this should allow running all 3 at the same time without any issues
    so="$dataDir/zyme-data/client/ubuntu12_32/vgui2_s.so"
    if [ -f "$so" ] && [ "$(${coreutils}/bin/dd if="$so" bs=1 skip=2144824 count=4 status=none)" != "Zyme" ]; then
      if [ "$(${coreutils}/bin/sha256sum "$so" | ${coreutils}/bin/cut -d' ' -f1)" = "b145138a1b7d5794e1665ccdd24ce022a487a4c5227b35c36b5384f65762ddb6" ]; then
        if ! printf 'Zyme\000\000' | ${coreutils}/bin/dd of="$so" bs=1 seek=2144824 conv=notrunc status=none 2>/dev/null; then
          echo "zyme: failed to patch window class" >&2
        fi
      else
        echo "zyme: unrecognized vgui2_s.so, leaving window class unchanged" >&2
      fi
    fi

    exec ${steamRun}/bin/steam-run "$dataDir/zyme" "$@"
  '';
in
stdenvNoCC.mkDerivation {
  pname = "zyme";
  inherit version;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ${launcher}/bin/zyme "$out/bin/zyme"
    install -Dm644 ${../assets/zyme-icon.png} "$out/share/icons/hicolor/256x256/apps/gg.zyme.Zyme.png"
    mkdir -p "$out/share/applications"
    cat > "$out/share/applications/gg.zyme.Zyme.desktop" <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=Zyme
    Comment=Custom Steam client for CS:OG
    Exec=zyme %u
    MimeType=x-scheme-handler/zyme;
    Icon=gg.zyme.Zyme
    Terminal=false
    Categories=Game;
    StartupNotify=true
    StartupWMClass=Zyme
    EOF
    runHook postInstall
  '';

  meta = {
    description = "Custom Steam client for CS:OG, a CS:GO/Steam revival project";
    homepage = "https://csog.pro";
    license = lib.licenses.unfreeRedistributable;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "zyme";
  };
}
