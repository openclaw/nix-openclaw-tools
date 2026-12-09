{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/sag/releases/download/v0.5.0/sag_0.5.0_darwin_arm64.tar.gz";
      hash = "sha256-R7FK8P5u1+uITNnwHyAxNwYykugpqxImmO9OOdWvunk=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/sag/releases/download/v0.5.0/sag_0.5.0_linux_amd64.tar.gz";
      hash = "sha256-r/sN5rFvBl5e6AzC8pFZ0aW+8HGQjYtUc/XnX0xQ+h4=";
    };
  };
in
stdenv.mkDerivation {
  pname = "sag";
  version = "0.5.0";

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
