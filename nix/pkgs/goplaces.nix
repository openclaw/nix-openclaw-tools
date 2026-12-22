{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.4/goplaces_0.5.4_darwin_arm64.tar.gz";
      hash = "sha256-K82jbbB1k3Z8Qr+bF6E4MonWS6rrtApR43cwBn2FY5A=";
    };
    "x86_64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.4/goplaces_0.5.4_darwin_amd64.tar.gz";
      hash = "sha256-0OqY1wbRR796/YqZnnOyl1nfQXEUWLJhrWwzJ1Eojp0=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.4/goplaces_0.5.4_linux_amd64.tar.gz";
      hash = "sha256-t7rVDDGRoIVyOmPQbYtmRkGXwPWZTEDVKOMkYsKtDuY=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.4/goplaces_0.5.4_linux_arm64.tar.gz";
      hash = "sha256-yBFdv7cvz0xmWLI96qI5HQ7efpHT8lDkZa4vVG4xLo0=";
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
  version = "0.5.4";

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
