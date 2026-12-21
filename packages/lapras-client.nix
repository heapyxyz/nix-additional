{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  curl,
  autoPatchelfHook,
  cacert,
  steam,
  bubblewrap,
  writeShellScriptBin,
  coreutils,
  extraPkgs ? pkgs: [ ],
  extraLibraries ? pkgs: [ ],
  extraEnv ? { },
  extraProfile ? "",
  extraCompatPackages ? [ ],
}:
let
  version = "2026-12-10";

  lapraspbs = stdenvNoCC.mkDerivation {
    pname = "lapraspbs";
    inherit version;

    src = fetchurl {
      url = "https://poke.houndstrike.net/installer/linux";
      hash = "sha256-2xnCtor+3/9ILHPpWjXn1H9f8tiOQKEAN0qsDvsqQaM=";
    };

    nativeBuildInputs = [ autoPatchelfHook ];
    buildInputs = [
      (lib.getLib curl)
      stdenv.cc.cc.lib
    ];

    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 "$src" "$out/bin/lapraspbs"
      runHook postInstall
    '';
  };

  client = stdenvNoCC.mkDerivation {
    pname = "lapras-client";
    inherit version;

    nativeBuildInputs = [
      lapraspbs
      cacert
    ];

    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = "sha256-n9ggb/7oRl+SG7p4JvMzkqMJy7xfQTHdkJ4wtbJ7ovk=";

    dontFixup = true;

    buildCommand = ''
      runHook preBuild
      export HOME="$TMPDIR/home"
      mkdir -p "$HOME"
      export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
      lapraspbs --platform linux --output "$out"
      runHook postBuild
    '';
  };

  extraCompatPaths = lib.makeSearchPathOutput "steamcompattool" "" extraCompatPackages;

  compatToolLinks = lib.concatMapStringsSep "\n" (
    tool:
    "${coreutils}/bin/ln -sfnT ${lib.escapeShellArg tool.steamcompattool} \"$compatDir\"/${
      lib.escapeShellArg (tool.pname or (lib.getName tool))
    }"
  ) extraCompatPackages;

  steamRun =
    (steam.override {
      inherit
        extraPkgs
        extraLibraries
        extraProfile
        ;
      extraEnv = {
        # use newer runtime libs before csgo's bundled ones
        LD_PRELOAD = "/usr/lib32/libstdc++.so.6:/usr/lib32/libgcc_s.so.1";
      }
      // lib.optionalAttrs (extraCompatPackages != [ ]) {
        STEAM_EXTRA_COMPAT_TOOLS_PATHS = extraCompatPaths;
      }
      // extraEnv;
    }).run;

  launcher = writeShellScriptBin "lapras-client" ''
    set -euo pipefail

    dataDir="''${XDG_DATA_HOME:-$HOME/.local/share}/lapras-client"

    if [ ! -f "$dataDir/launch_houndstrike.sh" ]; then
      ${coreutils}/bin/mkdir -p "$(${coreutils}/bin/dirname "$dataDir")"
      tmpDir="$(${coreutils}/bin/mktemp -d "$dataDir.tmp.XXXXXX")"
      trap '${coreutils}/bin/rm -rf "$tmpDir"' EXIT

      ${coreutils}/bin/cp -a --reflink=auto ${client}/. "$tmpDir/"
      ${coreutils}/bin/chmod -R u+w "$tmpDir"
      ${coreutils}/bin/rm -rf "$dataDir"
      ${coreutils}/bin/mv -T "$tmpDir" "$dataDir"
      trap - EXIT
    fi

    ${lib.optionalString (extraCompatPackages != [ ]) ''
      compatDir="$dataDir/compatibilitytools.d"
      ${coreutils}/bin/mkdir -p "$compatDir"
      ${compatToolLinks}
    ''}
    exec ${bubblewrap}/bin/bwrap \
      --unshare-ipc \
      --bind / / \
      --dev-bind /dev /dev \
      --tmpfs /dev/shm \
      --die-with-parent \
      ${steamRun}/bin/steam-run "$dataDir/launch_houndstrike.sh" "$@"
  '';
in
stdenvNoCC.mkDerivation {
  pname = "lapras-client";
  inherit version;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ${launcher}/bin/lapras-client "$out/bin/lapras-client"
    install -Dm644 ${../assets/lapras-client-icon.png} "$out/share/icons/hicolor/256x256/apps/lapras-client.png"
    mkdir -p "$out/share/applications"
    cat > "$out/share/applications/lapras-client.desktop" <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=Lapras Client
    Comment=Custom Steam client for Houndstrike
    Exec=lapras-client %U
    Icon=lapras-client
    Terminal=false
    Categories=Network;Game;
    StartupNotify=true
    StartupWMClass=Steam
    EOF
    runHook postInstall
  '';

  meta = {
    description = "Custom Steam client for Houndstrike, a CS:GO/Steam revival project";
    homepage = "https://houndstrike.net";
    license = lib.licenses.unfreeRedistributable;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "lapras-client";
  };
}
