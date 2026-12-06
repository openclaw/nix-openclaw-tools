{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/Peekaboo/releases/download/v4.9.11/peekaboo-macos-arm64.tar.gz";
      hash = "sha256-gc4/zszFMm1lCCAn4DUqrdIrxppsPfHL124f5K+ps2Q=";
    };
  };
in
stdenv.mkDerivation {
  pname = "peekaboo";
  version = "4.9.11";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    binary="$(find . -type f -name peekaboo -print -quit)"
    cp "$binary" "$out/bin/peekaboo"
    binaryDir="$(dirname "$binary")"
    for companion in "$binaryDir"/*.bundle "$binaryDir"/*.dylib; do
      if [ -e "$companion" ]; then
        cp -R "$companion" "$out/bin/"
      fi
    done
    chmod 0755 "$out/bin/peekaboo"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Lightning-fast macOS screenshots & AI vision analysis";
    homepage = "https://github.com/openclaw/Peekaboo";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "peekaboo";
  };
}
