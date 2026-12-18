{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.1/sonoscli_0.4.1_darwin_arm64.tar.gz";
      hash = "sha256-BKmfjj/wrUshz31LDLdJdmyZijLD8Y42jkEwCy3OAO4=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.1/sonoscli_0.4.1_linux_amd64.tar.gz";
      hash = "sha256-up83Ir9weATrfD0iLyfQPDwshMGzgxrTg7J4GvCFU+E=";
    };
    "aarch64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.1/sonoscli_0.4.1_linux_arm64.tar.gz";
      hash = "sha256-vCEVPMSNmUVndk7B3XErCQA9ItpjWdRB7raXfrqPYr0=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sonoscli";
  version = "0.4.1";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/doc/sonoscli"
    cp $(find . -type f -name sonos | head -1) "$out/bin/sonos"
    chmod 0755 "$out/bin/sonos"
    if [ -f LICENSE ]; then
      cp LICENSE "$out/share/doc/sonoscli/"
    fi
    if [ -f README.md ]; then
      cp README.md "$out/share/doc/sonoscli/"
    fi
    runHook postInstall
  '';

  meta = with lib; {
    description = "Control Sonos speakers from the command-line";
    homepage = "https://github.com/steipete/sonoscli";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "sonos";
  };
}
