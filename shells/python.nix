{
  pkgs ? import <nixpkgs> { config.allowUnfree = true; },
}:

let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in
pkgs.mkShell {
  packages = [ pkgs.uv ];

  buildInputs =
    with pkgs;
    [
      python313
      cmake
      ninja
      imagemagick
    ]
    ++ pkgs.lib.optional isLinux pkgs.pythonManylinuxPackages.manylinux2014Package;

  shellHook = pkgs.lib.optionalString isLinux ''
    export LD_LIBRARY_PATH="${pkgs.stdenv.cc.cc.lib.outPath}/lib:${pkgs.pythonManylinuxPackages.manylinux2014Package}/lib:$LD_LIBRARY_PATH"
    echo "🐍 Python dev shell loaded"
  '';
}

# Cleanup

# nix-shell ~/nixos-config/shells/python.nix
# uv store prune|clean
