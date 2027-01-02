{
  inputs = {
    agent-skills.url = "github:Kyure-A/agent-skills-nix";

    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };

    agent-toolkit = {
      url = "github:softaworks/agent-toolkit";
      flake = false;
    };

    ui-ux-pro-max-skill = {
      url = "github:nextlevelbuilder/ui-ux-pro-max-skill";
      flake = false;
    };

    make-interfaces-feel-better = {
      url = "github:jakubkrehel/make-interfaces-feel-better";
      flake = false;
    };

    better-icons = {
      url = "github:better-auth/better-icons";
      flake = false;
    };

    cloudflare-skills = {
      url = "github:cloudflare/skills";
      flake = false;
    };

    secretary-skills = {
      url = "github:zjm54321/secretary-skills";
      flake = false;
    };

    shuorenhua = {
      url = "github:MrGeDiao/shuorenhua/v3.0.1";
      flake = false;
    };
  };

  outputs = inputs: {
    homeManagerModules.default = {
      imports = [
        inputs.agent-skills.homeManagerModules.default
        (import ./home-manager.nix inputs)
      ];
    };
  };
}
