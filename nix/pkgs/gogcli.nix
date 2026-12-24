{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.51.0/gogcli_0.51.0_darwin_arm64.tar.gz";
      hash = "sha256-A7GlgGF2+hKwx2lVlGY/gKbRq2Zz7KyYK0cjW7Vpvyk=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.51.0/gogcli_0.51.0_linux_amd64.tar.gz";
      hash = "sha256-pM74MqRS2PHIlJlUXaJvdIvPNGYUvgb/Gpk5g2dTU+8=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.51.0/gogcli_0.51.0_linux_arm64.tar.gz";
      hash = "sha256-dG1fc5UtP9SiXqSwWM3mxDNyMUdlEuO5DcTBOinAp8k=";
    };
  };
in
stdenv.mkDerivation {
  pname = "gogcli";
  version = "0.51.0";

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
