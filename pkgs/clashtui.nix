{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  openssl,
  dbus,
  coreutils,
  mihomo,
  sing-box,
}:

rustPlatform.buildRustPackage rec {
  pname = "clashtui";
  version = "0.3.2-alpha.2";

  src = fetchFromGitHub {
    owner = "JohanChane";
    repo = "clashtui";
    tag = "v${version}";
    hash = "sha256-eDzLRKyP/gfUysBaBfoTERd98hiypuW+m90YTwMgN+U=";
  };

  cargoHash = "sha256-BSXFG+aN/iWcbNbU44b3++R9OpdmIfYvsCiWlrJGeW0=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    dbus
    openssl
  ];

  postInstall = ''
    mkdir -p $out/share/clashtui
    cp -r contrib $out/share/clashtui/contrib
  '';

  postFixup = ''
    wrapProgram $out/bin/clashtui \
      --unset http_proxy --unset https_proxy --unset all_proxy \
      --unset HTTP_PROXY --unset HTTPS_PROXY --unset ALL_PROXY
  '';

  meta = {
    description = "TUI proxy manager for Mihomo and sing-box";
    homepage = "https://github.com/JohanChane/clashtui";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "clashtui";
    platforms = lib.platforms.linux;
  };
}
