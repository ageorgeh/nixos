{
  description = "NixOS config with NVIDIA + GNOME + Home Manager";

  inputs = {
    # NixOS
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mac-app-util.url = "github:hraban/mac-app-util/2603ac444e3fbbec8e5baeb9c12b9730be2435ff";
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    # ---- hyprland ---- #
    # hyprland.url = "github:hyprwm/Hyprland/v0.56.2";
    # hyprland-plugins = {
    #   url = "github:hyprwm/hyprland-plugins";
    #   inputs.hyprland.follows = "hyprland";
    # };
    # hy3 = {
    #   url = "github:outfoxxed/hy3/hl0.56.0.1";
    #   inputs.hyprland.follows = "hyprland";
    # };
    hyprqt6engine = {
      url = "github:hyprwm/hyprqt6engine";
    };
    # # https://sakshatshinde.github.io/hyprcursor-themes/
    # rose-pine-hyprcursor = {
    #   url = "github:ndom91/rose-pine-hyprcursor";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   inputs.hyprlang.follows = "hyprland/hyprlang";
    # };

    # secrets
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # firefox addons
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    clipboard-sync = {
      url = "github:dnut/clipboard-sync";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    github-nix-ci = {
      url = "github:juspay/github-nix-ci";
    };

  };

  outputs =
    inputs@{
      nixpkgs,
      clipboard-sync,
      home-manager,
      darwin,
      nix-homebrew,
      homebrew-core,
      homebrew-cask,
      homebrew-bundle,
      self,
      ...
    }:
    let
      overlays = import ./overlays/default.nix {
        inherit inputs;
      };

      mkPkgs =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ overlays.default ];
          config.allowUnfree = true;
        };

      localSystem = "x86_64-linux";
      localPkgs = mkPkgs localSystem;
      updateExtenddb = localPkgs.writeShellApplication {
        name = "update-extenddb";
        runtimeInputs = [ localPkgs.nix-update ];
        text = ''
          exec nix-update extenddb --flake --build "$@"
        '';
      };
      updateGortex = localPkgs.writeShellApplication {
        name = "update-gortex";
        runtimeInputs = [ localPkgs.nix-update ];
        text = ''
          exec nix-update gortex --flake --build "$@"
        '';
      };

      mkHost =
        {
          hostName,
          system ? "x86_64-linux",
          wayland ? false,
          extraModules ? [ ],
        }:
        let
          pkgs = mkPkgs system;
        in
        nixpkgs.lib.nixosSystem {
          inherit system pkgs;

          specialArgs = { inherit inputs; };

          modules = [
            # host entrypoint
            (./hosts + "/${hostName}/default.nix")

            # shared integrations
            home-manager.nixosModules.home-manager
          ]
          ++ nixpkgs.lib.optionals wayland [ clipboard-sync.nixosModules.default ]
          ++ extraModules;
        };
    in
    {
      inherit overlays;
      overlay = overlays.default;

      # local
      lib = import ./lib/default.nix { };

      packages.${localSystem} = {
        local-audio-mcp = localPkgs.callPackage ./home/alex/audio-mcp { };
        extenddb = localPkgs.extenddb;
        gortex = localPkgs.gortex;
        inherit (localPkgs) openpencil-desktop openpencil-tools;
        cms-video-capture-tools = import ./home/alex/video-capture {
          pkgs = localPkgs;
          obs =
            self.nixosConfigurations.workstation.config.home-manager.users.alex.programs.obs-studio.finalPackage;
          homeDirectory = "/home/alex";
        };
        cms-resolve-editor = self.packages.${localSystem}.cms-video-capture-tools.editor;
        cms-resolve-python = self.packages.${localSystem}.cms-video-capture-tools.resolvePython;
      };

      apps.${localSystem} = {
        cms-resolve-python = {
          type = "app";
          program = "${self.packages.${localSystem}.cms-resolve-python}/bin/cms-resolve-python";
        };
        cms-resolve-editor = {
          type = "app";
          program = "${self.packages.${localSystem}.cms-resolve-editor}/bin/cms-resolve-editor";
        };
        cms-video-capture = {
          type = "app";
          program = "${self.packages.${localSystem}.cms-video-capture-tools}/bin/cms-video-capture";
        };
        cms-video-browser = {
          type = "app";
          program = "${self.packages.${localSystem}.cms-video-capture-tools}/bin/cms-video-browser";
        };
        cms-video-workspace = {
          type = "app";
          program = "${self.packages.${localSystem}.cms-video-capture-tools}/bin/cms-video-workspace";
        };
        update-extenddb = {
          type = "app";
          program = "${updateExtenddb}/bin/update-extenddb";
        };
        update-gortex = {
          type = "app";
          program = "${updateGortex}/bin/update-gortex";
        };
      };

      devShells = nixpkgs.lib.genAttrs [ localSystem "aarch64-darwin" ] (system: {
        python = import ./shells/python.nix { pkgs = mkPkgs system; };
      });

      nixosConfigurations = {
        workstation = mkHost {
          hostName = "workstation";
          wayland = true;
        };
        media = mkHost { hostName = "media"; };
      };

      darwinConfigurations = {
        laptop = darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          pkgs = mkPkgs "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            home-manager.darwinModules.home-manager
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                user = "alex";
                enable = true;
                taps = {
                  "homebrew/homebrew-core" = homebrew-core;
                  "homebrew/homebrew-cask" = homebrew-cask;
                  "homebrew/homebrew-bundle" = homebrew-bundle;
                };
                mutableTaps = false;
                autoMigrate = true;
              };
            }
            ./hosts/laptop/default.nix
          ];
        };
      };

      homeConfigurations.alex-darwin = home-manager.lib.homeManagerConfiguration {
        pkgs = mkPkgs "aarch64-darwin";
        extraSpecialArgs = {
          inherit inputs;
          hostName = "laptop";
        };
        modules = [ ./home/alex/default.nix ];
      };
    };
}
