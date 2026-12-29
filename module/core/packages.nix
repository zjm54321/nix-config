{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [
    (final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (pyFinal: pyPrev: {
          fastmcp = pyPrev.fastmcp.overridePythonAttrs (old: {
            # Upstream nixpkgs fastmcp 3.4.7 test_storage_data_structure fails against mcp_1 adding issuer=None.
            disabledTests = (old.disabledTests or [ ]) ++ [ "test_storage_data_structure" ];
          });
        })
      ];
    })
  ];

  environment.systemPackages = with pkgs; [
    git
    gnumake
    wget
    curl
    nushell
    helix
    just
    python313
  ];
}
