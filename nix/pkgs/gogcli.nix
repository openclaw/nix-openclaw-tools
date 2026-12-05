{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.48.3/gogcli_0.48.3_darwin_arm64.tar.gz";
      hash = "sha256-rj3wQHEpDvviJuUzMw7yVeeLmKfC8AyviHuv02vKW64=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.48.3/gogcli_0.48.3_linux_amd64.tar.gz";
      hash = "sha256-s5vPeTkt7w9t9Y0xfHi5cd+8ejr64qIoufsfZ14EGeI=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.48.3/gogcli_0.48.3_linux_arm64.tar.gz";
      hash = "sha256-8gTAQ4F4EmUqovwOoH9sHnBLU0q9UaV1Y4FailxzLfs=";
    };
  };
in
stdenv.mkDerivation {
  pname = "gogcli";
  version = "0.48.3";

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
