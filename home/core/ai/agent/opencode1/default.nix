{
  config,
  inputs,
  lib,
  pkgs,
  systemFlakeHost,
  ...
}:
let
  bash = pkgs.lib.getExe pkgs.bashInteractive;
  base = import ./base.nix;
  permissions = import ./permissions.nix;
  cli = builtins.fromJSON (builtins.readFile ./cli.json);
  main = config.programs.opencode-qol.settings;
  mainSlim = config.programs.opencode-qol.slim.settings;
  slim = builtins.fromJSON (builtins.readFile ./oh-my-opencode-slim.json);
  # Share model assignments, not marketplace agents or the main profile's tools.
  slimConfig = slim // {
    inherit (mainSlim) preset council;
    presets = lib.mapAttrs (_: builtins.intersectAttrs slim.agents) mainSlim.presets;
  };
  # Stock OpenCode overlays the entire catalog and ignores provider whitelists.
  # Use the same filter as QOL, with the gateway list baked into this profile.
  modelPolicy = import "${inputs.opencode-qol}/kernel/plugins/model-policy.nix" {
    inherit lib pkgs;
    originalProviders = main.providers;
  };
  plugins = builtins.fromJSON (builtins.readFile ./plugins.json);
  agents = import ./agents.nix // {
    inherit (main.agents) title;
  };
  opencodeWithFeatures = pkgs.writeShellScriptBin "opencode1" ''
    # Isolate this profile from the main QOL client.
    unset OPENCODE_CONFIG_DIR OPENCODE_CONFIG OPENCODE_CONFIG_CONTENT
    unset OPENCODE_CLI_CONFIG_CONTENT
    unset OPENCODE_DB OPENCODE_LOG_DIR OPENCODE_DISABLE_PROJECT_CONFIG
    unset OPENCODE_TEST_HOME OPENCODE_TUI_CONFIG OPENCODE_DISABLE_CHANNEL_DB
    export XDG_CONFIG_HOME="$HOME/.config/oc1"
    export XDG_DATA_HOME="$HOME/.local/share/oc1"
    export XDG_CACHE_HOME="$HOME/.cache/oc1"
    export XDG_STATE_HOME="$HOME/.local/state/oc1"
    export PATH="${pkgs.lib.makeBinPath [ pkgs.bun ]}:$PATH"
    export SHELL="${bash}"
    export OPENCODE_EXPERIMENTAL_BACKGROUND_SUBAGENTS=true
    export OPENCODE_EXPERIMENTAL_WEBSOCKETS="false"
    export OPENCODE_ENABLE_EXA=1
    exec ${pkgs.lib.getExe pkgs.opencode} "$@"
  '';
  agentsTemplate = pkgs.replaceVars ./AGENTS.md {
    inherit systemFlakeHost;
  };
  # Keep HM's settings/MCP generation, but isolate its declaration keys too.
  # Renaming the keys makes the default targets oc1/opencode/* without touching
  # the generated contents or colliding with QOL's standard opencode/* keys.
  upstreamModule = import "${inputs.home-manager}/modules/programs/opencode.nix" {
    inherit config lib pkgs;
  };
  upstreamConfig = upstreamModule.config.content;
  profileFiles = upstreamConfig.xdg.configFile // {
    "opencode/oh-my-opencode-slim.json".source =
      (pkgs.formats.json { }).generate "oc1-slim.json"
        slimConfig;
    "opencode/AGENTS.md".source = agentsTemplate;
  };
in
{
  disabledModules = [ "${inputs.home-manager}/modules/programs/opencode.nix" ];
  imports = [
    (
      upstreamModule
      // {
        config = upstreamModule.config // {
          content = upstreamConfig // {
            xdg = upstreamConfig.xdg // {
              configFile = builtins.listToAttrs (
                lib.mapAttrsToList (name: value: {
                  name = "oc1/${name}";
                  inherit value;
                }) profileFiles
              );
            };
          };
        };
      }
    )
  ];

  programs.opencode = {
    enable = true;
    enableMcpIntegration = true;
    package = opencodeWithFeatures // {
      inherit (pkgs.opencode) version;
    };
    inherit cli;
    agents.raw = ./raw.md;
    settings = base // {
      shell = bash;
      inherit agents;
      plugins = plugins ++ [ "${modelPolicy.package}" ];
      permission = permissions;
      inherit (modelPolicy) providers;
      experimental.image_generate = main.experimental.image_generate;
      policies = [
        {
          action = "provider.use";
          resource = "*";
          effect = "deny";
        }
      ]
      ++ map (resource: {
        action = "provider.use";
        inherit resource;
        effect = "allow";
      }) (builtins.attrNames main.providers);
    };
  };
}
