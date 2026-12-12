{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
in
{
  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];

  programs.zsh = {
    enable = true;
    profileExtra = lib.mkIf isDarwin ''
      typeset -U path
      path=("${config.home.profileDirectory}/bin" "''${path[@]}")
    '';
  };
  programs.fzf.enable = true;

  programs.direnv = lib.mkIf isDarwin {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
  };

  home.shellAliases = {
    tmux-source = "tmux source-file ~/.tmux.conf";
    nvim = "~/scripts/nvim-listen.sh";
  }
  // lib.optionalAttrs isLinux {
    home-build = "home-manager switch --flake ~/nixos-config#alex";

    # nixos

    # updates
    # nix run .#update-extenddb

    nixos-build = "sudo nixos-rebuild switch --flake ~/nixos-config#workstation";
    nixos-build-logs = "sudo nixos-rebuild switch --flake ~/nixos-config#workstation -L --show-trace --verbose";
    nixos-update = "sudo nix flake update --flake ~/nixos-config";

    nixos-sleep = "systemctl suspend";

    # hyprland
    logout = "hyprshutdown";
    shutdown = "hyprshutdown -t 'Shutting down...' --post-cmd 'systemctl poweroff'";
    reboot = "hyprshutdown -t 'Rebooting...' --post-cmd 'systemctl reboot'";
    hypr-restart = "hyprctl reload";

    tofi = "tofi-drun --drun-launch=true";
    tofi-clean = "rm -f ~/.cache/tofi-drun ~/.cache/tofi-compgen";

    # wayland
    code = "code --use-angle=vulkan";
  }
  // lib.optionalAttrs isDarwin {
    home-build = "sudo darwin-rebuild switch --flake ~/nixos-config#laptop";
  };

  # Delete unreachable store paths: sudo nix-collect-garbage -d
  # Deduplicate the store: sudo nix store optimise
  # List generations sudo nix-env -p /nix/var/nix/profiles/system --list-generations
  # Rebuild boot sudo nixos-rebuild boot --flake ~/nixos-config#workstation
  # sudo nixos-install --root / --flake ~/nixos-config#workstation

  programs.bash = {
    enable = true;
    bashrcExtra = ''
      ${lib.optionalString isLinux ''eval "$(direnv hook bash)"''}
      export NPM_ACCESS_TOKEN="$(cat ${config.age.secrets.npm-access-key.path})"
      export CONTEXT7_API_KEY="$(cat ${config.age.secrets.context7-key.path})"
      export OPENROUTER_API_KEY="$(cat ${config.age.secrets.openrouter-key.path})"
      export TYPESAFE_API_KEY="$(cat ${config.age.secrets.typesafe-api-key.path})"
      export MONID_API_KEY="$(cat ${config.age.secrets.monid-api-key.path})"
      ${lib.optionalString config.age.secrets.openai-key.enable ''
        export OPENAI_API_KEY="$(cat ${config.age.secrets.openai-key.path})"
      ''}
      ${lib.optionalString config.age.secrets.gemini-api-key.enable ''
        export GEMINI_API_KEY="$(cat ${config.age.secrets.gemini-api-key.path})"
      ''}
    '';
    # Open into fish if not already in fish
    # Cant put fish as login shell as it may cause issues https://nixos.wiki/wiki/Fish
    initExtra = lib.mkIf isLinux ''
      if [[ $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "fish" && -z ''${BASH_EXECUTION_STRING} ]]
      then
        shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
        exec ${pkgs.fish}/bin/fish $LOGIN_OPTION
      fi
    '';
  };

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      ${lib.optionalString isLinux "direnv hook fish | source"}
      set -x NPM_ACCESS_TOKEN (cat ${
        lib.replaceStrings [ "\${XDG_RUNTIME_DIR}" ] [ "$XDG_RUNTIME_DIR" ]
          config.age.secrets.npm-access-key.path
      }) 
      set -x CONTEXT7_API_KEY (cat ${
        lib.replaceStrings [ "\${XDG_RUNTIME_DIR}" ] [ "$XDG_RUNTIME_DIR" ]
          config.age.secrets.context7-key.path
      })
      set -x OPENROUTER_API_KEY (cat ${
        lib.replaceStrings [ "\${XDG_RUNTIME_DIR}" ] [ "$XDG_RUNTIME_DIR" ]
          config.age.secrets.openrouter-key.path
      })
      set -x TYPESAFE_API_KEY (cat ${
        lib.replaceStrings [ "\${XDG_RUNTIME_DIR}" ] [ "$XDG_RUNTIME_DIR" ]
          config.age.secrets.typesafe-api-key.path
      })
      set -x MONID_API_KEY (cat ${
        lib.replaceStrings [ "\${XDG_RUNTIME_DIR}" ] [ "$XDG_RUNTIME_DIR" ]
          config.age.secrets.monid-api-key.path
      })
      ${lib.optionalString config.age.secrets.openai-key.enable ''
        set -x OPENAI_API_KEY (cat ${
          lib.replaceStrings [ "\${XDG_RUNTIME_DIR}" ] [ "$XDG_RUNTIME_DIR" ]
            config.age.secrets.openai-key.path
        })
      ''}
      ${lib.optionalString config.age.secrets.gemini-api-key.enable ''
        set -x GEMINI_API_KEY (cat ${
          lib.replaceStrings [ "\${XDG_RUNTIME_DIR}" ] [ "$XDG_RUNTIME_DIR" ]
            config.age.secrets.gemini-api-key.path
        })
      ''}

    '';
  };
}
