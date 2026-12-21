{ lib, stdenv, fetchurl, ffmpeg, makeWrapper }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.4/camsnap_0.6.4_darwin_arm64.tar.gz";
      hash = "sha256-OtIDJfACoCqHsTpVV9BIQAjXHtRxJA7MRfqdkbKDKP4=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.4/camsnap_0.6.4_linux_amd64.tar.gz";
      hash = "sha256-o10Qs+DIwSuU/FZSRJ9IeC7z/O4WJcuSmYPPXgpOLqM=";
    };
    "aarch64-linux" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.4/camsnap_0.6.4_linux_arm64.tar.gz";
      hash = "sha256-fMh01Ed/NOppfHKsLFTbZEcAMOX1W70eUZ4RrvDr6SU=";
    };
  };
in
stdenv.mkDerivation {
  pname = "camsnap";
  version = "0.6.4";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  nativeBuildInputs = [ makeWrapper ];
  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/doc/camsnap"
    cp $(find . -type f -name camsnap | head -1) "$out/bin/camsnap"
    chmod 0755 "$out/bin/camsnap"
    wrapProgram "$out/bin/camsnap" --prefix PATH : "${lib.makeBinPath [ ffmpeg ]}"
    if [ -f LICENSE ]; then
      cp LICENSE "$out/share/doc/camsnap/"
    fi
    if [ -f README.md ]; then
      cp README.md "$out/share/doc/camsnap/"
    fi
    runHook postInstall
  '';

  meta = with lib; {
    description = "One command to grab frames, clips, or motion alerts from RTSP/ONVIF cams";
    homepage = "https://github.com/steipete/camsnap";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "camsnap";
  };
}
