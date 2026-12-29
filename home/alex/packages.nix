{
  pkgs,
  lib,
  hostName ? "",
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;

  # Codex spawns MCP servers from temporary threads. Bubblewrap's parent-death
  # signal follows that thread; stdin EOF already handles normal MCP shutdown.
  resolveMcpFhs = pkgs.davinci-resolve-studio.override {
    buildFHSEnv = args: pkgs.buildDavinciResolveFHSEnv (args // { dieWithParent = false; });
  };
  resolveMcp = pkgs.writeShellScriptBin "davinci-resolve-mcp" ''
    exec ${lib.getExe resolveMcpFhs} \
      ${pkgs.davinci-resolve-studio.davinci}/bin/ResolveMCP "$@"
  '';
in
{
  home.file.".local/share/cms/blender-characters" = lib.mkIf (hostName == "workstation" || hostName == "laptop") {
    source = pkgs.callPackage ./blender-characters.nix { };
  };

  home.packages =
    with pkgs;
    [
      # Fonts
      nerd-fonts.jetbrains-mono
      atkinson-hyperlegible-mono # Provides "Atkinson Hyperlegible Mono"
      ibm-plex

      file
      killall

      timewarrior

      thunderbird # Email client

      #
      # Development
      #
      jq
      bun
      pnpm
      nodejs_24
      # nodejs_24.pkgs.aws-cdk # AWS CDK globally installed
      # nodejs_24.pkgs.prettier
      typescript
      tailwindcss_4
      cargo # For building rust
      lua
      # playwright-test
      # playwright-driver.browsers
      gh

      # Formatters
      prettierd # Prettier
      stylua # Formatting for .lua
      eslint_d # Eslint
      nixfmt # Nix formatter
      oxfmt
      oxlint

      dart-sass # SASS globally installed
      imagemagick # Image manipulation
      luajitPackages.magick
      socat # Socket connection
      mkcert # Certificate generation
      awscli2 # AWS CLI
      aws-sam-cli # AWS SAM CLI
      lsof # List open files
      rsync
      typst # Latex alternative
      pandoc # Document conversion
      # Go
      go # Go programming language

      discord # Discord - maybe in the future change to a better client
      # insomnia # API client
      yaak # API client
      drawio # Drawio desktop

      # pdf
      qpdf
      poppler-utils

      # DynamoDB tooling
      # nosql-workbench

      # llms
      rtk # Reduce token usage by wrapping cli commands

      # cli tools
      libarchive # Unzipping etc bsdtar -xf Sue_Ellen_Francisco.zip
      unzip
      zip # Easier zipping
      ripgrep # faster grep - Used by nvim plugs
      tree
      util-linux # System utils
      ncdu # sudo ncdu --exclude /home/alex/Drive /
      dua
      cloc # Count lines of code

      lynx # Used by nvim plugs
      lua51Packages.tiktoken_core # Used by copilot-chat nvim: https://github.com/CopilotC-Nvim/CopilotChat.nvim#optional-dependencies
      gnumake # Make
      openssl # OpenSSL
      # obsidian # Note taking
      kitty # Terminal emulator
      tmux # Terminal multiplexer
      webfontkitgenerator # Generating fonts
      ffmpeg

      #
      # Nvim
      #
      tree-sitter
      ripgrep
      fd
      lazygit
      neovim-remote
      tmuxinator

      # lsp
      lua-language-server # Lua
      typescript-language-server # TS
      vtsls # TS
      svelte-language-server # Svelte
      tailwindcss-language-server # Tailwind
      nixd # Nix
      tombi # TOML
      yaml-language-server # yaml
      vscode-langservers-extracted # JSON
      mdx-language-server # MDX
      bash-language-server # Bash
      glsl_analyzer # Shaders
      gopls # Go language server
      tinymist # Typst

    ]
    ++ lib.optionals isLinux (
      with pkgs;
      [
        chatgpt
        gortex
        davinci-resolve-studio
        resolveMcp
        (pkgs.callPackage ./audio-mcp { })
        direnv

        # Google drive
        rclone
        fuse

        # Resource monitoring
        btop # Better top
        nvtopPackages.nvidia # Nvidia top
        iperf

        # Hyprland
        hyprsunset
        hyprpaper
        hyprpicker # Color picker
        hyprshot # Screenshot tool
        hyprshutdown # Graceful logout
        hyprpolkitagent # Auth agent

        # File system tools
        thunar # File manager
        tumbler # Thumbnailing service
        thunar-volman # disk volume management

        # Dolphin + KDE file-manager features
        kdePackages.dolphin
        kdePackages.dolphin-plugins
        kdePackages.kio-extras
        kdePackages.kio-fuse
        kdePackages.kio-admin
        kdePackages.ark

        # Epub reader
        foliate

        # thumbnails / previews
        kdePackages.ffmpegthumbs
        kdePackages.kdegraphics-thumbnailers

        # Qt/KDE look
        kdePackages.breeze
        kdePackages.breeze-icons
        kdePackages.qtwayland
        papirus-icon-theme
        kde-gruvbox

        # SMB / network shares
        samba
        cifs-utils

        # local network discovery
        avahi
        nssmdns

        dnsutils

        mako # Notification daemon
        libnotify
        inotify-tools

        ookla-speedtest

        tofi # App selector
        inkscape
        potrace

        # Settings
        wdisplays # display settings
        lxqt.pavucontrol-qt # sound volume manager
        wlogout # logout/lock GUI

        tidal-hifi

        # images
        gimp
        loupe

        # DAW
        reaper
        surge-xt

        # 3D
        (if hostName == "workstation" then pkgsCuda.blender else blender)

        vlc

        localsend
      ]
    )
    ++ lib.optionals isDarwin (
      with pkgs;
      [
        ghostscript
        (pkgs.callPackage ../../hosts/laptop/blender.nix { })
        reaper
        fontconfig
        dejavu_fonts # Condensed Bold for Social educational overlays
        vlc-bin
        qbittorrent
        (python314.withPackages (ps: [ ps.numpy ]))
        tiddl
        uv
      ]
    )
    ++ lib.optionals (hostName == "workstation" || hostName == "laptop") [
      pkgs.localsend-cli
      pkgs.openpencil-desktop
      pkgs.openpencil-tools
      pkgs.yt-dlp
    ]
    ++ lib.optionals (isLinux && hostName == "workstation") [
      pkgs.sccache
    ];
}
