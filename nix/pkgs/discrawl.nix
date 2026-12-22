{ lib, stdenv, fetchurl }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.25.1/discrawl_0.25.1_darwin_arm64.tar.gz";
      hash = "sha256-X1GaY9J1z3duZypMJDuC/FxmjECDSFP9z/ZKXLr6mxw=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.25.1/discrawl_0.25.1_linux_amd64.tar.gz";
      hash = "sha256-Rctrhl1cvkwE+3/DGkiiHNFXeB3qZRTtV8UEtDk8f7E=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/discrawl/releases/download/v0.25.1/discrawl_0.25.1_linux_arm64.tar.gz";
      hash = "sha256-wqQLN+VURxr2YBOpQ+3OA3bv08jNBc7/3ga3cWxQWm8=";
    };
  };
in
stdenv.mkDerivation {
  pname = "discrawl";
  version = "0.25.1";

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
