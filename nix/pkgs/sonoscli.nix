{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.2/sonoscli_0.4.2_darwin_arm64.tar.gz";
      hash = "sha256-pEab0XnkrVY9WgtD/F/qxhM/GfcEhE0/huoBayNYmFA=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.2/sonoscli_0.4.2_linux_amd64.tar.gz";
      hash = "sha256-ekqXuxk6eIHu5+Lxyg82unf77Fxpim70f6/60wWnmB8=";
    };
    "aarch64-linux" = {
      url = "https://github.com/steipete/sonoscli/releases/download/v0.4.2/sonoscli_0.4.2_linux_arm64.tar.gz";
      hash = "sha256-03uObqlW4z16Zk2r3iCmWuMNYyEwz3vEw4IFGD22qVY=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sonoscli";
  version = "0.4.2";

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
