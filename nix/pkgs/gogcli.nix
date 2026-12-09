{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.49.0/gogcli_0.49.0_darwin_arm64.tar.gz";
      hash = "sha256-5o/3/kptzFCCybhp7Dpkgf166Rd7FGkWpy03XJ5Vb+I=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.49.0/gogcli_0.49.0_linux_amd64.tar.gz";
      hash = "sha256-+eOCoQLqbgpNUTix91Z2j5vIsI59n9hOIpFcvXCrUkQ=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.49.0/gogcli_0.49.0_linux_arm64.tar.gz";
      hash = "sha256-IAyTXk2f3FIQbX4pzdCoRc/iehWBXLakfZRwogRIcQU=";
    };
  };
in
stdenv.mkDerivation {
  pname = "gogcli";
  version = "0.49.0";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    cp gog "$out/bin/gog"
    chmod 0755 "$out/bin/gog"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Google CLI for Gmail, Calendar, Drive, and Contacts";
    homepage = "https://github.com/openclaw/gogcli";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "gog";
  };
}
