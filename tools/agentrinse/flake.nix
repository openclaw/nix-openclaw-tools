{
  description = "OpenClaw plugin for AgentRinse storage inventory";
  inputs.nixpkgs.follows = "root/nixpkgs";
  inputs.root.url = "path:../..";

  outputs = { root, nixpkgs, ... }:
    let
      systems = builtins.attrNames root.packages;
    in {
      packages = nixpkgs.lib.genAttrs systems (system: { inherit (root.packages.${system}) agentrinse; });
      openclawPlugin = system:
        let tool = root.packages.${system}.agentrinse;
        in {
          name = "agentrinse";
          packages = [ tool ];
          skills = [ "${tool}/lib/agentrinse/skills/agentrinse" ];
          needs = { stateDirs = []; requiredEnv = []; };
        };
    };
}
