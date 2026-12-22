{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.3/goplaces_0.5.3_darwin_arm64.tar.gz";
      hash = "sha256-ol1RYoh034T83AGj2uTXN0GGETaLRNW7lXo4t3GW7JQ=";
    };
    "x86_64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.3/goplaces_0.5.3_darwin_amd64.tar.gz";
      hash = "sha256-iBRq/YDZGhwyAFcN8jxNM0UxR9do8rVxGLM3DTh9u78=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.3/goplaces_0.5.3_linux_amd64.tar.gz";
      hash = "sha256-41+iZR6Ztr2OatBeairNoeNrlreF28Fuge1eV6A5uzI=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.3/goplaces_0.5.3_linux_arm64.tar.gz";
      hash = "sha256-fXsodyr49fVKxnbeYiBl02wi/qXdOH+5krmnO0w9Z3U=";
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
  version = "0.5.3";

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
