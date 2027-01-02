{
  "$schema" = "https://opencode.ai/config.json";
  default_agent = "orchestrator";
  instructions = [ "~/.config/oc1/opencode/AGENTS.md" ];
  # ACP owns compression.
  compaction.auto = false;
  lsp = {
    nixd = {
      command = [ "nixd" ];
      extensions = [ ".nix" ];
    };
  };
}
