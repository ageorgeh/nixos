{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
in
{
  imports = [
    inputs.agenix.homeManagerModules.default

    ./programs.nix # programs (with options)
    ./video-capture.nix # opt-in workstation recording profile and tools
    ./packages.nix # list of packages

    ./services.nix

    ./ssh.nix # SSH config
    ./secrets.nix # age secrets config

    ./shell.nix # Shell aliases
    ./environment.nix # Env variables

    ./filesystem.nix # home files
    ./workspace.nix

    ./theme.nix # gtk theme config

    ./desktop.nix # xdg desktop entries
    ./systemd.nix # User daemons
  ];

  home.username = "alex";
  home.homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/alex" else "/home/alex";
  home.stateVersion = "24.11";

  programs.home-manager.enable = true;

  fonts.fontconfig.enable = true;
}
