{ pkgs, ... }:

let
  antigravityCliWithEehub =
    (pkgs.writeShellScriptBin "agy" ''
      if [[ -z "''${EEHUB_API_URL:-}" || -z "''${EEHUB_API_KEY:-}" ]]; then
        echo "agy: EEHUB_API_URL and EEHUB_API_KEY must be set" >&2
        exit 1
      fi

      eehub_base_url="''${EEHUB_API_URL%/}"
      eehub_base_url="''${eehub_base_url%/v1}"

      export GOOGLE_GEMINI_BASE_URL="$eehub_base_url"
      export GEMINI_API_KEY="$EEHUB_API_KEY"
      exec ${pkgs.lib.getExe pkgs.antigravity-cli} "$@"
    '').overrideAttrs
      {
        pname = "antigravity-cli";
        inherit (pkgs.antigravity-cli) version;
      };
in
{
  programs.antigravity-cli = {
    enable = true;
    package = antigravityCliWithEehub;
    mutableSettings = true;
    enableMcpIntegration = true;
    settings = {
      modelProvider = "gemini";
      model = "Gemini 4 Hydrogen (High)";
    };
  };
}
