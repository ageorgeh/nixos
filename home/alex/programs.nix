{
  lib,
  pkgs,
  config,
  ...
}:

{
  # Git
  programs.git = {
    enable = true;
    signing.format = null;
    settings = {
      user = {
        email = "aghornung@gmail.com";
        name = "Alexander Hornung";
      };
      pull = {
        rebase = false;
      };

      init = {
        defaultBranch = "main";
      };
    };
  };

  # KeepassXC
  programs.keepassxc.enable = true;

  # Google Chrome
  # Extension installation is managed system-wide in the workstation config,
  # since Chrome on Linux does not load per-user external extensions.
  programs.google-chrome = {
    enable = true;
    commandLineArgs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ "--ozone-platform=x11" ];
  };

  # vscode
  # currently i do extensions through nix here and then all other vscode config through their UI
  # its too difficult to do it here
  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
    mutableExtensionsDir = false;
  };

  # Vim
  # programs.vim.enable = true;

  # Yazi file manager
  # ./dotfiles/config/yazi - for theme configuration
  programs.yazi = {
    enable = true;
    # enableZshIntegration = true;
    # enableBashIntegration = true;
    shellWrapperName = "y";

    settings = {
      manager = {
        show_hidden = true;
      };
      preview = {
        max_width = 1000;
        max_height = 1000;
      };
    };
  };

  # Waybar
  # programs.waybar = {
  #   enable = false;
  #   package = pkgs.waybar;
  # };

  # Neovim
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    withNodeJs = true; # for LSPs like tsserver
    withPython3 = true;
    withRuby = false;
    sideloadInitLua = true;
    # extraLuaPackages = ps: [ ps.magick ];
    extraPackages = lib.optional (
      pkgs ? tsrs && lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.tsrs
    ) pkgs.tsrs;
  };

  # OBS
  programs.obs-studio = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;

    package = pkgs.obs-studio.override {
      cudaSupport = true;
    };

    plugins = with pkgs.obs-studio-plugins; [
      obs-pipewire-audio-capture
    ];
  };

  # firefox
  programs.firefox = {
    enable = true;
    # configPath = "${config.xdg.configHome}/mozilla/firefox"; # new behavior
    configPath = ".mozilla/firefox"; # legacy behavior
    profiles = {
      default = {
        id = 0;
        name = "default";
        isDefault = true;
        settings = {
          "ui.systemUsesDarkTheme" = 1;
          "extensions.autoDisableScopes" = 0;
          "privacy.userContext.enabled" = true;
          "privacy.userContext.ui.enabled" = true;
        };
        # Ordinary tabs remain personal; keep these IDs stable to preserve logins.
        containers = {
          Tabstop = {
            id = 10;
            color = "blue";
            icon = "briefcase";
          };
          Emulsive = {
            id = 11;
            color = "green";
            icon = "briefcase";
          };
        };
        containersForce = true;
        extensions = {
          force = true;
          packages = with pkgs.nur.repos.rycee.firefox-addons; [
            # search here
            # https://nur.nix-community.org/repos/rycee/

            ublock-origin
            keepassxc-browser
            floccus
            auto-tab-discard
            tab-session-manager
            multi-account-containers
          ];
        };
      };

      airvpn = {
        id = 1;
        name = "airvpn";
        isDefault = false;
        settings = {
          "ui.systemUsesDarkTheme" = 1;
          "extensions.autoDisableScopes" = 0;
        };
        extensions = {
          force = true;
          packages = with pkgs.nur.repos.rycee.firefox-addons; [
            ublock-origin
            keepassxc-browser
            floccus
            auto-tab-discard
          ];
        };
      };

    };
  };
}
