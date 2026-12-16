- ## Nixos host
  - Move nixos-config to ~/code instead of ~. To match the rest of the code
- ## Darwin host
- ## Media host

  - pannal ugoos build out soon upgrade
    - https://github.com/pannal/CoreELEC/releases

- nvim config

  - [Primeagen 99](https://github.com/ThePrimeagen/99)

- Make it so that something like a github action or something runs periodically nixos-update to update the flake

  - Creates a PR with the update
  - Checks that everything is cached and only creates the PR once everything is in the cache for all 3 systems
  - https://www.reddit.com/r/NixOS/comments/1bo8l1f/how_to_obtain_most_recent_cached_version_of/

nix path-info ".#darwinConfigurations.laptop.system" --system "aarch64-darwin"

nix path-info --derivation ".#darwinConfigurations.laptop.system"
nix-store -q --outputs /nix/store/czj8yigzkfpwlds06jbaqfyhxkr5jppv-darwin-system-26.05.0fc4e7a.drv
nix path-info -r "/nix/store/zndqfli07663g4f6f8jw9hqkg0krircn-darwin-system-26.05.0fc4e7a"



evaluation warning: stdenv.isLinux is deprecated, use stdenv.hostPlatform.isLinux instead
evaluation warning: stdenv.isDarwin is deprecated, use stdenv.hostPlatform.isDarwin instead
evaluation warning: 'nvtopPackages.nvidia' has been replaced by 'nvtop', which supports all GPU families
evaluation warning: 'nvtopPackages.nvidia' has been replaced by 'nvtop', which supports all GPU families
evaluation warning: 'system' has been renamed to/replaced by 'stdenv.hostPlatform.system'
evaluation warning: The xorg package set has been deprecated, 'xorg.libxcb' has been renamed to 'libxcb'

Github runners seem to get built during the process though im pretty sure we dont use them at all here
