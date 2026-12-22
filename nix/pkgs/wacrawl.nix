{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/wacrawl/releases/download/v0.5.6/wacrawl_0.5.6_darwin_arm64.tar.gz";
      hash = "sha256-nlrq4Su3MCE5o9S4i3g+AQrsxSYedDEyW3MEqo/lFpg=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/wacrawl/releases/download/v0.5.6/wacrawl_0.5.6_linux_amd64.tar.gz";
      hash = "sha256-DBz2iRZYhE49KurM0s3b7Meklzwwi4rqgzOpI0hHl1A=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/wacrawl/releases/download/v0.5.6/wacrawl_0.5.6_linux_arm64.tar.gz";
      hash = "sha256-fz6be1c+XSLoAtFzYoErP7SY2QwVQq0Yp5pM3QC5jXY=";
    };
  };
in
stdenv.mkDerivation {
  pname = "wacrawl";
  version = "0.5.6";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/doc/wacrawl"
    cp $(find . -type f -name wacrawl | head -1) "$out/bin/wacrawl"
    chmod 0755 "$out/bin/wacrawl"
    if [ -f LICENSE ]; then
      cp LICENSE "$out/share/doc/wacrawl/"
    fi
    if [ -f README.md ]; then
      cp README.md "$out/share/doc/wacrawl/"
    fi
    runHook postInstall
  '';

  meta = with lib; {
    description = "Read-only local archive and search for WhatsApp Desktop data";
    homepage = "https://github.com/steipete/wacrawl";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "wacrawl";
  };
}
