{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sag/releases/download/v0.6.2/sag_0.6.2_darwin_arm64.tar.gz";
      hash = "sha256-Y/fMR0kTveGhcgrHeLo1gn5s9JPdUOckiQ70ObF0e58=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sag/releases/download/v0.6.2/sag_0.6.2_linux_amd64.tar.gz";
      hash = "sha256-yza5X1zU+w0boRwh+J7s7wK2mogiXCZWDkMNMaCCVgs=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sag";
  version = "0.6.2";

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
