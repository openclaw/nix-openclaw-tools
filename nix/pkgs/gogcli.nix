{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.48.2/gogcli_0.48.2_darwin_arm64.tar.gz";
      hash = "sha256-ZEA+mXHEmuZPYtr+dKSQ2Mb+tssauvap0BgLuuElEj4=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.48.2/gogcli_0.48.2_linux_amd64.tar.gz";
      hash = "sha256-x7NoEVUmBHFABokaWFb+uM+5i1gOml7sGIi1VKzFy6E=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.48.2/gogcli_0.48.2_linux_arm64.tar.gz";
      hash = "sha256-HG42qraRkQ5+siCYyr6HCPzDwLvYi3JU/FDfzLAWNVM=";
    };
  };
in
stdenv.mkDerivation {
  pname = "gogcli";
  version = "0.48.2";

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
