{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.2/goplaces_0.5.2_darwin_arm64.tar.gz";
      hash = "sha256-VRF9uKrKk8CeXm63YXEUpDxOJm3uaWq3BVT0TYpBMmw=";
    };
    "x86_64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.2/goplaces_0.5.2_darwin_amd64.tar.gz";
      hash = "sha256-DtcJfj5mWBqGUQNXw4qMrPNbOHVETELFmiJGwSi1dxo=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.2/goplaces_0.5.2_linux_amd64.tar.gz";
      hash = "sha256-ZROLMZ+yU1hrnigY/8A8/M21RFNabDmrhbZIMpll7Pg=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.2/goplaces_0.5.2_linux_arm64.tar.gz";
      hash = "sha256-UzijKoUSEzViATcJnDHSb0SU89bH1PJ4/iO80g6O9ig=";
    };
  };

  meta = with lib; {
    description = "Modern Go client + CLI for the Google Places API (New)";
    homepage = "https://github.com/openclaw/goplaces";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "goplaces";
  };

in
stdenv.mkDerivation {
  pname = "goplaces";
  version = "0.5.2";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/doc/goplaces"
    cp $(find . -type f -name goplaces | head -1) "$out/bin/goplaces"
    chmod 0755 "$out/bin/goplaces"
    if [ -f LICENSE ]; then
      cp LICENSE "$out/share/doc/goplaces/"
    fi
    if [ -f README.md ]; then
      cp README.md "$out/share/doc/goplaces/"
    fi
    runHook postInstall
  '';

  inherit meta;
}
