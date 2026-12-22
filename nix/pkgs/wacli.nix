{ lib, stdenv, fetchurl, autoPatchelfHook }:

let
  sources = {
    "aarch64-darwin" = {
      url = "https://github.com/openclaw/wacli/releases/download/v0.30.1/wacli_0.30.1_darwin_arm64.tar.gz";
      hash = "sha256-YpQEWNqBqMx/ts2kHsd7aLHa8qKlXnk3UkylXiqQWKw=";
    };
    "x86_64-linux" = {
      url = "https://github.com/openclaw/wacli/releases/download/v0.30.1/wacli_0.30.1_linux_amd64.tar.gz";
      hash = "sha256-jAqDerSPQL+Hm66ep2JcEkesaxCauCrZ2LZrVFf2vLw=";
    };
    "aarch64-linux" = {
      url = "https://github.com/openclaw/wacli/releases/download/v0.30.1/wacli_0.30.1_linux_arm64.tar.gz";
      hash = "sha256-gOzJejKps2WdXNSLvK6wwJaTwefeIGf78HMUyFqlkNU=";
    };
  };
in
stdenv.mkDerivation {
  pname = "wacli";
  version = "0.30.1";

  # Upstream builds ./cmd/wacli with Go 1.27+, CGO_ENABLED=1 and sqlite_fts5.
  src = fetchurl sources.${stdenv.hostPlatform.system};

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.libc ];

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    tar -xzf "$src"
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 wacli "$out/bin/wacli"
    install -Dm644 LICENSE "$out/share/doc/wacli/LICENSE"
    install -Dm644 README.md "$out/share/doc/wacli/README.md"
    runHook postInstall
  '';

  meta = with lib; {
    description = "WhatsApp linked-device CLI for synchronization, search, and sending";
    homepage = "https://github.com/openclaw/wacli";
    license = licenses.mit;
    platforms = builtins.attrNames sources;
    mainProgram = "wacli";
  };
}
