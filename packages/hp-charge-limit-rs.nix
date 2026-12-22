{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  acpica-tools,
}:

rustPlatform.buildRustPackage rec {
  pname = "hp-charge-limit-rs";
  version = "0.6.3";

  src = fetchFromGitHub {
    owner = "kralonur";
    repo = "hp-charge-limit-rs";
    rev = "v${version}";
    hash = "sha256-SMzhIQq6quhUANQkWJcL1LXmQzJU9VADnGl2vFeY4to=";
  };

  cargoHash = "sha256-w4ffuQQGgSn2u+1bZ9xoTle7dU02mJiRvypV8PM5+bM=";

  nativeBuildInputs = [ makeWrapper ];

  postPatch = ''
    substituteInPlace src/service/systemd.rs \
      --replace-fail 'const SYSTEMCTL: &str = "/usr/bin/systemctl";' 'const SYSTEMCTL: &str = "systemctl";'
  '';

  postFixup = ''
    wrapProgram $out/bin/hp-charge-limit-rs --prefix PATH : ${lib.makeBinPath [ acpica-tools ]}
  '';

  meta = {
    description = "HP laptop battery charge limiter for Linux";
    homepage = "https://github.com/kralonur/hp-charge-limit-rs";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "hp-charge-limit-rs";
    platforms = lib.platforms.linux;
  };
}
