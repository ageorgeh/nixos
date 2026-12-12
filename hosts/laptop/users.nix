{
  inputs,
  pkgs,
  config,
  ...
}:

{
  users = {
    groups = {
      alex = { };
    };
    users = {
      alex = {
        name = "alex";
        home = "/Users/alex";
        isHidden = false;
        shell = pkgs.zsh;
      };
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "pre-nix";

    extraSpecialArgs = {
      inherit inputs;
      hostName = "laptop";
    };

    users.alex =
      { lib, ... }:
      {
        imports = [
          ../../home/alex/default.nix
          ./spotlight.nix
        ];

        home.activation.screenshotDirectory = lib.mkIf (config.system.defaults.screencapture.location != null) (
          lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run mkdir -p ${lib.escapeShellArg config.system.defaults.screencapture.location}
          ''
        );
      };
  };
}
