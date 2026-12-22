{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sag/releases/download/v0.6.1/sag_0.6.1_darwin_arm64.tar.gz";
      hash = "sha256-BRbkQXQ6lUHLYZb+X5FihsuF5fG5WGzQ04u9e8+pm8E=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sag/releases/download/v0.6.1/sag_0.6.1_linux_amd64.tar.gz";
      hash = "sha256-Y3IpIIDZU1pw9j21dHfxmzH6e+1u9yXfOJgoKhqEe6A=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sag";
  version = "0.6.1";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    cp sag "$out/bin/sag"
    chmod 0755 "$out/bin/sag"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Command-line ElevenLabs TTS with mac-style flags";
    homepage = "https://github.com/steipete/sag";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "sag";
  };
}
