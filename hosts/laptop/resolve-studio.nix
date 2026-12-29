{ pkgs, lib, ... }:
let
  # Reuse nixpkgs' version and download request, without building its Linux application.
  inherit (pkgs.davinci-resolve-studio) version;
  source = pkgs.davinci-resolve-studio.davinci.src;
  hashes = {
    "21.2.1" = "sha256-bLPKo2xrQ7VGH0SsRFHS7gr/QHZMglyusNnpRVkoN+g=";
  };
  archive =
    pkgs.runCommandLocal "resolve-studio-${version}.zip"
      {
        inherit (source)
          REQJSON
          DOWNLOADSURL
          SITEURL
          REFERID
          SSL_CERT_FILE
          ;
        nativeBuildInputs = [
          pkgs.curl
          pkgs.jq
        ];
        impureEnvVars = lib.fetchers.proxyImpureEnvVars;
        outputHashMode = "flat";
        outputHashAlgo = "sha256";
        outputHash =
          hashes.${version}
            or (throw "Pin the Resolve Studio ${version} Mac ZIP hash in hosts/laptop/resolve-studio.nix");
      }
      ''
        set -euo pipefail
        id=$(curl -fsS --compressed "$DOWNLOADSURL" |
          jq -er --arg title 'DaVinci Resolve Studio ${version}' '
            [.downloads[] | .urls["Mac OS X"][]? |
             select(.downloadTitle == $title or .downloadTitle == ($title + " Update")) |
             .downloadId] | unique | if length == 1 then .[0] else error("Expected one Mac installer") end')
        url=$(curl -fsS --compressed "$SITEURL/$id" \
          -A 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36' \
          -H 'Accept: application/json, text/plain, */*' \
          -H 'Content-Type: application/json;charset=UTF-8' \
          -H 'Origin: https://www.blackmagicdesign.com' \
          -e "https://www.blackmagicdesign.com/support/download/$REFERID/Mac%20OS%20X" \
          --data-binary "$REQJSON")
        [[ "$url" == https://sw.blackmagicdesign.com/* ]]
        curl -fsSL --retry 3 "$url" -o "$out"
      '';

  contents = "/Applications/DaVinci Resolve/DaVinci Resolve.app/Contents";
  python = "${contents}/Applications/ResolvePython";
  install = pkgs.writeShellApplication {
    name = "install-resolve-studio";
    text = ''
      python="${python}"
      installed=$(/usr/sbin/pkgutil --pkg-info-plist com.blackmagic-design.Manifest 2>/dev/null |
        /usr/bin/plutil -extract pkg-version raw -o - - 2>/dev/null || true)
      if [[ -x "$python" && "$installed" == "${version}" ]]; then
        exit 0
      fi
      if /usr/bin/pgrep -x Resolve >/dev/null; then
        echo "Quit DaVinci Resolve before installing Studio ${version}." >&2
        exit 1
      fi
      echo "Installing DaVinci Resolve Studio ${version}..."
      work=$(/usr/bin/mktemp -d /private/tmp/resolve-studio.XXXXXXXX)
      cleanup() {
        if [[ -d "$work/disk" ]]; then
          /usr/bin/hdiutil detach "$work/disk" -quiet || return 1
        fi
        /bin/rm -rf "$work"
      }
      trap cleanup EXIT
      /usr/bin/unzip -q "${archive}" -d "$work"
      /usr/bin/hdiutil attach -readonly -nobrowse -noautoopen -quiet \
        -mountpoint "$work/disk" "$work/DaVinci_Resolve_Studio_${version}_Mac.dmg"
      pkg="$work/disk/Install Resolve ${version}.pkg"
      /usr/sbin/pkgutil --check-signature "$pkg" |
        /usr/bin/grep -F 'Developer ID Installer: Blackmagic Design Inc (9ZGFBWLSYP)'
      /usr/sbin/installer -pkg "$pkg" -target /
      [[ -x "$python" ]] || { echo "Studio did not install $python" >&2; exit 1; }
    '';
  };
in
{
  system.activationScripts.postActivation.text = lib.mkAfter ''
    ${lib.getExe install}
  '';
  home-manager.users.alex.home.packages = [
    # CMS batch recovery starts Resolve by this name on both machines.
    (pkgs.writeShellScriptBin "davinci-resolve-studio" ''
      exec "${contents}/MacOS/Resolve" "$@"
    '')
    (pkgs.writeShellScriptBin "cms-resolve-python" ''
      exec "${python}" "$@"
    '')
  ];
}
