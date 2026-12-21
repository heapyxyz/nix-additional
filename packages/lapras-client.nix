{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  curl,
  autoPatchelfHook,
  cacert,
  steam,
  writeShellScriptBin,
  coreutils,
  extraPkgs ? pkgs: [ ],
  extraLibraries ? pkgs: [ ],
  extraEnv ? { },
  extraProfile ? "",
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

  steamRun =
    (steam.override {
      inherit
        extraPkgs
        extraLibraries
        extraEnv
        extraProfile
        ;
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

    exec ${steamRun}/bin/steam-run "$dataDir/launch_houndstrike.sh" "$@"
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
    runHook postInstall
  '';

  meta = {
    description = "Custom Steam client revival (Lapras / Houndstrike)";
    homepage = "https://houndstrike.net";
    license = lib.licenses.unfreeRedistributable;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "lapras-client";
  };
}
