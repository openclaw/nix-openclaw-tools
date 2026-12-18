{ lib, stdenv, fetchurl, nodejs_24, pnpm_11, fetchPnpmDeps, pnpmConfigHook
, makeWrapper, git, sqlite, lsof, util-linux, jq }:

let
  pname = "agentrinse";
  version = "1.4.0";
  # The registry package contains the compiled CLI and skill. The matching
  # Git tag supplies the pnpm lock and workspace settings omitted from npm.
  release = fetchurl {
    url = "https://registry.npmjs.org/agentrinse/-/agentrinse-${version}.tgz";
    hash = "sha256-ZUN5cihHHwRCMoCpWDA8VVyDBfqzSN4aUgDi0Kd9Qpg=";
  };
  src = fetchurl {
    url = "https://github.com/vincentkoc/agentrinse/archive/refs/tags/v${version}.tar.gz";
    hash = "sha256-9TgONYcxnzYT70phMGiBKF0BJGqL3V75kKeiKke7HNA=";
  };
  pnpmInstallFlags = [ "--prod" ];
  pnpmDeps = fetchPnpmDeps {
    inherit pname version src pnpmInstallFlags;
    pnpm = pnpm_11;
    fetcherVersion = 4;
    hash = "sha256-iQUWF4KFnrnknQzjHpq+jqQ7tfkIs9NvrgTa3ZdFNx4=";
  };
  runtimeTools = [ git sqlite lsof ] ++ lib.optional stdenv.hostPlatform.isLinux util-linux;
in
stdenv.mkDerivation {
  inherit pname version src pnpmDeps pnpmInstallFlags;
  nativeBuildInputs = [ nodejs_24 pnpm_11 pnpmConfigHook makeWrapper ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/agentrinse" "$out/bin"
    tar -xzf ${release} --strip-components=1 -C "$out/lib/agentrinse"
    # pnpm writes build-local store paths to installer metadata. Node uses only the module links.
    rm -f node_modules/.modules.yaml node_modules/.pnpm-workspace-state-v1.json
    cp -R node_modules "$out/lib/agentrinse/"
    makeWrapper ${nodejs_24}/bin/node "$out/bin/agentrinse" \
      --add-flags "$out/lib/agentrinse/dist/cli.js" --suffix PATH : ${lib.makeBinPath runtimeTools}
    runHook postInstall
  '';
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/agentrinse" --version)" = "${version}"
    test -s "$out/lib/agentrinse/skills/agentrinse/SKILL.md"
    ${nodejs_24}/bin/node -e 'require(process.argv[1]).sizeof("int")' "$out/lib/agentrinse/node_modules/koffi"
    export HOME="$TMPDIR/home" XDG_STATE_HOME="$TMPDIR/state"
    export OPENCLAW_STATE_DIR="$HOME/.openclaw-example"
    mkdir -p "$OPENCLAW_STATE_DIR/memory"
    "$out/bin/agentrinse" audit --providers openclaw --no-state --redact --json > report.json
    ${jq}/bin/jq -e '.status == "ok" and (.data.findings | length == 1) and
      all(.data.findings[]; .resource.adapter == "openclaw" and (.candidateActions | length == 0))' report.json
    test ! -e "$XDG_STATE_HOME"
    runHook postInstallCheck
  '';
  meta = with lib; {
    description = "Inventory agent storage and review cleanup plans";
    homepage = "https://github.com/vincentkoc/agentrinse";
    license = licenses.mit;
    platforms = [ "aarch64-darwin" "x86_64-linux" "aarch64-linux" ];
    mainProgram = "agentrinse";
  };
}
