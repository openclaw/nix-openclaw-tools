{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.4/sonoscli_0.4.4_darwin_arm64.tar.gz";
      hash = "sha256-ddsiQdIumbwn0DZBXfKTritlwOJFF7o2gAviDuAe6sw=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.4/sonoscli_0.4.4_linux_amd64.tar.gz";
      hash = "sha256-8pP7ZOqYSzjuFensyg/M5kog2WHuEcwWIqhWu128MaE=";
    };
    "aarch64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.4/sonoscli_0.4.4_linux_arm64.tar.gz";
      hash = "sha256-3h+XenvLWkD7csnoKjuNrq2z18aB8jfww/ixpI89Jno=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sonoscli";
  version = "0.4.4";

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
