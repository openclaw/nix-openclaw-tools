{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.25.3/discrawl_0.25.3_darwin_arm64.tar.gz";
      hash = "sha256-XPJMjoboJkub+y8NPoH80K44AfHc9uo0sSquyEhqoOw=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.25.3/discrawl_0.25.3_linux_amd64.tar.gz";
      hash = "sha256-FX0JICdEBSYJHJN9Vieomjcx5SiCzHXNsABspSQ8WII=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.25.3/discrawl_0.25.3_linux_arm64.tar.gz";
      hash = "sha256-hFStmcXL4yI70qdHtMBvGDz1nkaUapYLR8oCc84xon8=";
    };
  };
in
stdenv.mkDerivation {
  pname = "discrawl";
  version = "0.25.3";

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
