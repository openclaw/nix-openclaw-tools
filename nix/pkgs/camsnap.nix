{ lib, stdenv, fetchurl, ffmpeg, makeWrapper }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.5/camsnap_0.6.5_darwin_arm64.tar.gz";
      hash = "sha256-H2BQ5cVwdoGXBzg4IWS0KuTVk/j4KK+lBQVr9hOsgmU=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.5/camsnap_0.6.5_linux_amd64.tar.gz";
      hash = "sha256-sU6hfvS00+S25bjS7BYxX2bSUYMm4uNVIX+6I3CoNHA=";
    };
    "aarch64-linux" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.5/camsnap_0.6.5_linux_arm64.tar.gz";
      hash = "sha256-DojUt5vZvBxOyWg+baNCEqEA0CSJXYuFxnNSgAlACDA=";
    };
  };
in
stdenv.mkDerivation {
  pname = "camsnap";
  version = "0.6.5";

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
