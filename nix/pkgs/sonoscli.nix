{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.3/sonoscli_0.4.3_darwin_arm64.tar.gz";
      hash = "sha256-dNJa0u2D/ZnltuwuKjZ4sC16fS4GJsmrCp4PXYUYAfY=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.3/sonoscli_0.4.3_linux_amd64.tar.gz";
      hash = "sha256-GxzlwrkdQYsn1XCymxmDomzK3vNs3w0BgaBpS8O9FJw=";
    };
    "aarch64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.3/sonoscli_0.4.3_linux_arm64.tar.gz";
      hash = "sha256-kmv0aBrGswm+UNpWXWvrt4ZYpv3kEnlFaSrTvd2bGQ0=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sonoscli";
  version = "0.4.3";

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
