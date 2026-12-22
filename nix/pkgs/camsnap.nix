{ lib, stdenv, fetchurl, ffmpeg, makeWrapper }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.6/camsnap_0.6.6_darwin_arm64.tar.gz";
      hash = "sha256-xZ/6wH4CYGo/45KuAj+PGN7a+4sV7x0Y9Zv0+amf3k8=";
    };
    "x86_64-linux" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.6/camsnap_0.6.6_linux_amd64.tar.gz";
      hash = "sha256-eUA+7++6LI6Q4V4C43RSDG3JNzqzkv0aEA/0soxHCQY=";
    };
    "aarch64-linux" = {
      url = "https://github.com/steipete/camsnap/releases/download/v0.6.6/camsnap_0.6.6_linux_arm64.tar.gz";
      hash = "sha256-H7ScStxUl6b+eJbmqg7LZhZZtaouuvSYc5pj3Buou/8=";
    };
  };
in
stdenv.mkDerivation {
  pname = "camsnap";
  version = "0.6.6";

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
