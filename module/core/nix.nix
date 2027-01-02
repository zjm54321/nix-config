{ secret, ... }:
{
  nix = {
    channel.enable = false;
    extraOptions = ''
      access-tokens = ${secret.nix-github-access-tokens}
    '';
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [ "https://mirrors.cernet.edu.cn/nix-channels/store" ];
    };
  };
}
