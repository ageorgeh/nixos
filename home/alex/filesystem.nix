{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:

let
  mkSymlinkAttrs = inputs.self.lib.mkSymlinkAttrs {
    inherit pkgs;
    context = inputs.self;
    runtimeRoot = "${config.home.homeDirectory}/nixos-config";
    hm = config.lib; # same as: inputs.home-manager.lib.hm;
  };
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  linuxDotfiles = [
    ".config/Code/code-flags.conf"
    ".config/code-flags.conf"
    ".config/hypr"
    ".config/mako"
    ".config/scripts/layout-bun"
    ".config/scripts/quicksettings.sh"
    ".config/tofi"
    ".config/uwsm"
    ".config/waybar"
  ];
  isLinuxDotfile = name: lib.any (path: name == path || lib.hasPrefix "${path}/" name) linuxDotfiles;
in
{
  # Directory structure
  xdg.userDirs = lib.mkIf pkgs.stdenv.isLinux {
    enable = true;
    createDirectories = true;
    setSessionVariables = true;
    extraConfig = {
      # Create a custom directory for code
      CODE = "${config.home.homeDirectory}/code";
      AWS = "${config.home.homeDirectory}/.aws";
    };
  };

  home.file = {
    "Pictures/wallpapers" = {
      recursive = true;
      source = ./wallpapers;
    };

    # ".aws/config" = {
    #   text = ''
    # [default]
    # sso_session = my-sso
    # sso_account_id = 471112897136
    # sso_role_name = AdministratorAccess
    # region = ap-southeast-2

    # [sso-session my-sso]
    # sso_start_url = https://d-97674522b7.awsapps.com/start/#
    # sso_region = ap-southeast-2
    # sso_registration_scopes = sso:account:access
    #   '';
    # };

  }
  // lib.optionalAttrs (!isDarwin) {
    # To find the paths: nix eval nixpkgs#atkinson-hyperlegible-next.outPath
    # Linux-style font path
    # ".local/share/fonts/NerdFonts/JetBrainsMono".source =
    #   "${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono";

    # ".local/share/fonts/AtkinsonHyperLegibleNext".source =
    #   "${pkgs.atkinson-hyperlegible-next}/share/fonts";

    ".local/share/color-schemes/Gruvbox.colors".source =
      "${pkgs.kde-gruvbox}/share/color-schemes/Gruvbox.colors";
  }
  // lib.optionalAttrs isDarwin {
    # macOS standard font path
    "Library/Fonts/JetBrainsMono Nerd Font.ttf".source =
      "${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFont-Regular.ttf";
    # Also include for tofi
    ".local/share/fonts/NerdFonts/JetBrainsMono".source =
      "${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono";

  }
  // lib.optionalAttrs isDarwin (mkSymlinkAttrs {
    # Karabiner watches the config directory for changes.
    ".config/karabiner" = {
      source = ../../hosts/laptop/karabiner;
      outOfStoreSymlink = true;
    };
  })
  // lib.filterAttrs (name: _: !isDarwin || !isLinuxDotfile name) (mkSymlinkAttrs {
    ".tmux.conf" = {
      source = ./dotfiles/.tmux.conf;
      outOfStoreSymlink = true;
    };
    # ".agents" = {
    #   source = ./dotfiles/.agents;
    #   outOfStoreSymlink = true;
    #   recursive = true;
    # };

    "scripts" = {
      source = ./dotfiles/scripts;
      outOfStoreSymlink = true;
      recursive = true;
    };

    ".config" = {
      source = ./dotfiles/config;
      outOfStoreSymlink = true;
      recursive = true;
    };
  })
  // builtins.removeAttrs (mkSymlinkAttrs {
    ".codex" = {
      source = ./dotfiles/.codex;
      outOfStoreSymlink = true;
      recursive = true;
    };
  }) [
    ".codex/config.toml"
    ".codex/config.macos.toml"
  ]
  // mkSymlinkAttrs {
    ".codex/config.toml" = {
      source = if isDarwin then ./dotfiles/.codex/config.macos.toml else ./dotfiles/.codex/config.toml;
      outOfStoreSymlink = true;
    };
  };
}
