{
  inputs,
  pkgs,
  ...
}:
let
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
    slim.settings.preset = "default";
    billionContext.settings.network.throttle429Enabled = false;
  };
}
