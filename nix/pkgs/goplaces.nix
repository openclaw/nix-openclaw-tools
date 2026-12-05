{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.1/goplaces_0.5.1_darwin_arm64.tar.gz";
      hash = "sha256-PPFhxGSdSnX0tv7UsRSzm00OPAAUNa1jcGcktCupqzc=";
    };
    "x86_64-darwin" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.1/goplaces_0.5.1_darwin_amd64.tar.gz";
      hash = "sha256-evnVjxp/JtmRDtdHHMKzdS45D+nyaL5cqcPqkDqrsP0=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.1/goplaces_0.5.1_linux_amd64.tar.gz";
      hash = "sha256-rTP3RO2jtOuOBxGz8tUStJrD1p5f5MxQn80eG2OYu8M=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/goplaces/releases/download/v0.5.1/goplaces_0.5.1_linux_arm64.tar.gz";
      hash = "sha256-h4W3IlKRxtBA8SfB/j44I5cPpxqgImDWEXTZjVEm5IQ=";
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
  version = "0.5.1";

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
