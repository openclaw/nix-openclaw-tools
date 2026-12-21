{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.24.0/discrawl_0.24.0_darwin_arm64.tar.gz";
      hash = "sha256-B3xi6670NEm0MUHh9LW3FTjrehZIVzpMtvZVYuiT/qQ=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.24.0/discrawl_0.24.0_linux_amd64.tar.gz";
      hash = "sha256-ASpMMf2COOvr3GHOMi6o6LKdY7D6FfvX9Om9Yq4jmOs=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.24.0/discrawl_0.24.0_linux_arm64.tar.gz";
      hash = "sha256-5HQcywpPBcREiBqaRPbidrKAox4Qi7e3Bp88Gqwh2F8=";
    };
  };
in
stdenv.mkDerivation {
  pname = "discrawl";
  version = "0.24.0";

  src = fetchurl sources.${stdenv.hostPlatform.system};

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/share/doc/discrawl"
    cp $(find . -type f -name discrawl | head -1) "$out/bin/discrawl"
    chmod 0755 "$out/bin/discrawl"
    if [ -f LICENSE ]; then
      cp LICENSE "$out/share/doc/discrawl/"
    fi
    if [ -f README.md ]; then
      cp README.md "$out/share/doc/discrawl/"
    fi
    runHook postInstall
  '';

  meta = with lib; {
    description = "Mirror Discord into SQLite and search server history locally";
    homepage = "https://github.com/openclaw/discrawl";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "discrawl";
  };
}
