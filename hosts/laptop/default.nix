{
  config,
  inputs,
  pkgs,
  ...
}:
let
  user = "alex";
  homeDir = config.users.users.${user}.home;
  secrets = inputs.self + "/secrets";
in
{
  # imports
  imports = [

    ./users.nix
    ./extenddb.nix
    ./resolve-studio.nix
    # ./dock.nix
  ];

  # Fontconfig looks here for the rules that load Home Manager's font directories.
  environment.etc."fonts/fonts.conf".text = ''
    <fontconfig>
      <include prefix="xdg" ignore_missing="yes">fontconfig/conf.d</include>
      <dir>/Library/Fonts</dir>
      <dir>/System/Library/Fonts</dir>
      <dir>~/Library/Fonts</dir>
      <cachedir prefix="xdg">fontconfig</cachedir>
    </fontconfig>
  '';

  homebrew = {
    enable = true;
    casks = [
      "docker-desktop"
      "eddie"
      "figma"
      "fl-studio"
      "gimp"
      "google-drive"
      "karabiner-elements"
      "malwarebytes"
      "microsoft-excel"
      "microsoft-powerpoint"
      "microsoft-teams"
      "microsoft-word"
      "monitorcontrol"
      "netspot"
      "playcover-community"
      "steam"
      "tidal"
      "tor-browser"
      "tradingview"
      "unnaturalscrollwheels"
      "wireshark-app"
      "zoom"
    ];
  };

  # Give Kitty's Fish sessions the system PATH and aliases, including nixos-build.
  programs.fish.enable = true;

  # Match Hyprland's 600 ms delay and 25 Hz exactly, even if macOS rounds the preference.
  launchd.user.agents.keyboard-repeat.serviceConfig = {
    RunAtLoad = true;
    ProgramArguments = [
      "/usr/bin/hidutil"
      "property"
      "--set"
      (builtins.toJSON {
        HIDInitialKeyRepeat = 600000000;
        HIDKeyRepeat = 40000000;
      })
    ];
  };

  programs.mas = {
    enable = true;
    update = false;
    packages = {
      "AdBlock Pro for Safari" = 1018301773;
      # Keep the App Store IDs for the installed iWork 14.5 apps.
      Keynote = 409183694;
      Numbers = 409203825;
      Pages = 409201541;
      "Mail+ for Gmail" = 1216244845;
      "Microsoft Outlook" = 985367838;
      OneDrive = 823766827;
      "Unzip - RAR ZIP 7Z Unarchiver" = 1537056818;
      WhatsApp = 310633997;
      Xcode = 497799835;
    };
  };

  nix = {
    enable = true;
    package = pkgs.nix;
    settings = {
      trusted-users = [
        "@admin"
        "${user}"
      ];
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
      ];
      trusted-substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };

    # https://nixos.wiki/wiki/Storage_optimization
    # gc = {
    #     automatic = true;
    #     dates = "weekly";
    #     options = "--delete-older-than 30d";
    #   };
    #   optimise = {
    #     automatic = true;
    #     dates = [ "weekly" ];
    #   };

  };

  # time.timeZone = "Australia/Melbourne";
  # i18n.defaultLocale = "en_AU.UTF-8";
  # i18n.extraLocaleSettings = {
  #   LC_ADDRESS = "en_AU.UTF-8";
  #   LC_IDENTIFICATION = "en_AU.UTF-8";
  #   LC_MEASUREMENT = "en_AU.UTF-8";
  #   LC_MONETARY = "en_AU.UTF-8";
  #   LC_NAME = "en_AU.UTF-8";
  #   LC_NUMERIC = "en_AU.UTF-8";
  #   LC_PAPER = "en_AU.UTF-8";
  #   LC_TELEPHONE = "en_AU.UTF-8";
  #   LC_TIME = "en_AU.UTF-8";
  # };

  environment.shellAliases = {
    nixos-build = "sudo darwin-rebuild switch --flake ~/nixos-config#laptop";
  };

  # Secrets
  # age.identityPaths = [
  #   "${ssh}/id_ed25519_agenix"
  # ];

  security.pam.services.sudo_local.touchIdAuth = true;

  system = {
    checks.verifyNixPath = false;
    primaryUser = user;
    defaults = {
      LaunchServices = {
        LSQuarantine = false;
      };

      ".GlobalPreferences" = {
        "com.apple.mouse.scaling" = -1.0;
      };

      # KeyRepeat is in 1/60 s. The regular nix-darwin option only accepts integers.
      CustomUserPreferences.NSGlobalDomain.KeyRepeat = 2.4;
      NSGlobalDomain = {
        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        ApplePressAndHoldEnabled = false;

        InitialKeyRepeat = 36;
        "com.apple.mouse.tapBehavior" = 1;
        "com.apple.sound.beep.volume" = 0.0;
        "com.apple.sound.beep.feedback" = 0;
      };
      dock = {
        autohide = false;
        show-recents = false;
        launchanim = true;
        mouse-over-hilite-stack = true;
        orientation = "left";
        tilesize = 36;
        mru-spaces = false;
        persistent-apps = [
          "/System/Applications/Apps.app"
          "${homeDir}/Applications/Home Manager Trampolines/Firefox.app"
          "${homeDir}/Applications/Home Manager Trampolines/kitty.app"
          "/Applications/ChatGPT.app"
          "/System/Applications/Calendar.app"
          "/System/Applications/Notes.app"
          "/System/Applications/System Settings.app"
        ];
        persistent-others = [
          {
            folder = {
              path = "${homeDir}/Downloads";
              arrangement = "date-added";
              displayas = "stack";
              showas = "grid";
            };
          }
        ];
      };
      finder = {
        _FXShowPosixPathInTitle = false;
        FXPreferredViewStyle = "Nlsv";
        FXDefaultSearchScope = "SCcf";
        NewWindowTarget = "Other";
        NewWindowTargetPath = "file://${homeDir}/code/";
        ShowPathbar = true;
        ShowStatusBar = true;
        AppleShowAllExtensions = true;
      };
      controlcenter.BatteryShowPercentage = true;
      menuExtraClock.Show24Hour = true;
      screencapture = {
        location = "${homeDir}/Pictures/Screenshots";
        target = "file";
      };
      trackpad = {
        Clicking = true;
        TrackpadThreeFingerDrag = false;
      };
    };
  };

  system.stateVersion = 5;
}
