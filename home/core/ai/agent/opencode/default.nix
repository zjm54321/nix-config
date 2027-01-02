{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  slimDefaults = builtins.fromJSON (
    builtins.readFile "${inputs.opencode-qol}/kernel/defaults/oh-my-opencode-slim.json"
  );
  # Keep QOL's ordering, but resolve its fallback references against the gateway.
  gatewayModel =
    model:
    if model.id == "openrouter/moonshotai/kimi-k3" then
      model // { id = "openrouter/moonshotai/kimi-k3.1-pro"; }
    else if
      (model.id == "openrouter/deepseek/deepseek-v4.1-flash" && model.variant == "medium")
      || (model.id == "openrouter/z-ai/glm-5.3-flash" && model.variant == "xhigh")
    then
      model // { variant = "high"; }
    else
      model;
  lineups = presets: {
    inherit (presets) default;
    default_with_fallback = lib.mapAttrs (
      _: role: if role ? model then role // { model = map gatewayModel role.model; } else role
    ) presets.default_with_fallback;
  };

  # Temporary upstream fix for Gemini effort variants after a provider package
  # override: keep Google GenerateContent, but rebuild its thinkingConfig fields.
  # https://github.com/anomalyco/opencode/issues/72091
  # https://github.com/anomalyco/opencode/pull/72105
  # Remove this patch once the pinned opencode-qol input includes that fix.
  opencodeWithGeminiVariantFix =
    inputs.opencode-qol.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
      (old: {
        patches = (old.patches or [ ]) ++ [
          ./patches/gemini-provider-variants.patch
        ];
      });
in
{
  imports = [
    inputs.opencode-qol.homeManagerModules.default
  ];

  programs.opencode-qol = {
    enable = true;
    package = pkgs.symlinkJoin {
      name = "opencode-qol-wrapper";
      paths = [ opencodeWithGeminiVariantFix ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/opencode" --set BILI_THROTTLE_429 0
      '';
    };
    settings = builtins.fromJSON (builtins.readFile ./opencode.json);
    slim.settings = {
      preset = "default";
      presets = lineups slimDefaults.presets;
      council.presets = lineups slimDefaults.council.presets;
    };
    billionContext.settings.network.throttle429Enabled = false;
  };
}
