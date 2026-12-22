{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sag/releases/download/v0.7.1/sag_0.7.1_darwin_arm64.tar.gz";
      hash = "sha256-kSEmaiMBdD27FZ8kNrC3MHh8ikQsY4G4mxajkR/y+kY=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sag/releases/download/v0.7.1/sag_0.7.1_linux_amd64.tar.gz";
      hash = "sha256-aHLvpIT7vGTFr+Dx/FA+mF+q9kUk5d3/IsiNlzuOzZ0=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sag";
  version = "0.7.1";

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
