{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # Remove this patch when upstream includes the Tahoe icon fix.
  iconPatch = pkgs.fetchurl {
    url = "https://github.com/hraban/mac-app-util/pull/44.diff";
    hash = "sha256-pTBySRs0ku000LrwcLb80wgEg9mTCLnzF6B5hT0jjFI=";
  };
  macAppUtil = inputs.mac-app-util.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    src = pkgs.runCommand "main.lisp" { nativeBuildInputs = [ pkgs.patch ]; } ''
      cp ${old.src} main.lisp
      chmod u+w main.lisp
      patch --fuzz=0 main.lisp < ${iconPatch}
      cp main.lisp "$out"
    '';
  });
  buildLaunchers = pkgs.writeShellApplication {
    name = "build-spotlight-launchers";
    runtimeInputs = [ macAppUtil pkgs.coreutils ];
    text = ''
      source=$1
      destination=$2
      if [[ ! -L "$source" || ! -d "$source" ]]; then
        echo "Missing the Home Manager app symlink at $source" >&2
        exit 1
      fi
      if [[ -L "$destination" || ( -e "$destination" && ! -f "$destination/.nixos-config-managed" ) ]]; then
        echo "Refusing to replace unmanaged launchers at $destination" >&2
        exit 1
      fi

      stage=$(mktemp -d "$(dirname "$destination")/.spotlight-launchers.XXXXXXXX.noindex")
      cleanup() {
        if [[ -d "$stage/previous" && ! -e "$destination" ]]; then
          mv "$stage/previous" "$destination" || return
        fi
        rm -rf "$stage"
      }
      trap cleanup EXIT

      mkdir "$stage/launchers"
      shopt -s nullglob
      for app in "$source"/*.app "$source"/*/*.app; do
        launcher="$stage/launchers/$(basename "$app")"
        mac-app-util mktrampoline "$app/" "$launcher"
        # Code signing requires the copied icon resources to live inside the launcher.
        for resource in "$launcher/Contents/Resources/"*.icns "$launcher/Contents/Resources/Assets.car"; do
          if [[ -L "$resource" ]]; then
            cp -L "$resource" "$resource.local"
            mv -f "$resource.local" "$resource"
          fi
        done
        /usr/bin/codesign --force --sign - "$launcher"
        /usr/bin/codesign --verify --strict "$launcher"
      done
      touch "$stage/launchers/.nixos-config-managed"

      if [[ -d "$destination" ]]; then
        mv "$destination" "$stage/previous"
      fi
      mv "$stage/launchers" "$destination"
    '';
  };
in
{
  home.activation.spotlightLaunchers = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${lib.getExe buildLaunchers} \
      "$HOME"/${lib.escapeShellArg config.targets.darwin.linkApps.directory} \
      "$HOME/Applications/Home Manager Trampolines"
  '';
}
