{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.50.1/gogcli_0.50.1_darwin_arm64.tar.gz";
      hash = "sha256-T06Mopl44oxlT14Xh1yMcgQG/Qkunm3wDB46VxG0b7I=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.50.1/gogcli_0.50.1_linux_amd64.tar.gz";
      hash = "sha256-zxYH5UERRZpcVyTG5OI9z5DXQe9gBAtNNOSXkqBsQwg=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.50.1/gogcli_0.50.1_linux_arm64.tar.gz";
      hash = "sha256-FY1JeGa6qKkV/aUmbtxkwicmBHjj62UJ9cTVrIGhb4M=";
    };
  };
in
stdenv.mkDerivation {
  pname = "gogcli";
  version = "0.50.1";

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
