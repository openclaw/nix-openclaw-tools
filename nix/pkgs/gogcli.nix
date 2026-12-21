{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.50.0/gogcli_0.50.0_darwin_arm64.tar.gz";
      hash = "sha256-5vXKl8Ua5cOAC8KN8HgxUTDfbmDDkO+J31H2m0HYr4A=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.50.0/gogcli_0.50.0_linux_amd64.tar.gz";
      hash = "sha256-IBHGMOs5b46Lq1V1rL8fcVPtdMjrJ42NmLo3vhGHzZU=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.50.0/gogcli_0.50.0_linux_arm64.tar.gz";
      hash = "sha256-0/a+nWKGU+J0s7PbrKBNYQxBFnA4JYH+ckcR4j1WV3o=";
    };
  };
in
stdenv.mkDerivation {
  pname = "gogcli";
  version = "0.50.0";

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
