{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.52.0/gogcli_0.52.0_darwin_arm64.tar.gz";
      hash = "sha256-7IqwXX/yu2AUPF/X9FHVmiQ5cNOcy5u+zmSyxK63yNM=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.52.0/gogcli_0.52.0_linux_amd64.tar.gz";
      hash = "sha256-F9FD77d6HvWC5xtntB8cyoFWYDgPDT6oiSF1ZUsSxQ0=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/gogcli/releases/download/v0.52.0/gogcli_0.52.0_linux_arm64.tar.gz";
      hash = "sha256-z+qRUy1lmQwNQc9fidzhlyEOWiMNxPLLzgSi+6Jnmzc=";
    };
  };
in
stdenv.mkDerivation {
  pname = "gogcli";
  version = "0.52.0";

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
