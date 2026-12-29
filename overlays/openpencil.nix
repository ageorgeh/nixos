final: prev:
let
  version = "0.18.0";
  macDesktop = prev.stdenvNoCC.mkDerivation {
    pname = "openpencil-desktop";
    inherit version;
    src = prev.fetchurl {
      url = "https://github.com/open-pencil/open-pencil/releases/download/v${version}/OpenPencil_aarch64.app.tar.gz";
      hash = "sha256-Qx6NUow/PfQkfI2h5EDRuHbJDIpaobMANVbQDIj21xA=";
    };
    dontUnpack = true;
    dontFixup = true; # Preserve the signed application bundle.
    installPhase = ''
      mkdir -p "$out/Applications"
      tar -xzf "$src" -C "$out/Applications"
      test -d "$out/Applications/OpenPencil.app"
    '';
    meta.platforms = [ "aarch64-darwin" ];
  };
  linuxDesktop = prev.stdenv.mkDerivation {
    pname = "openpencil-desktop";
    inherit version;
    # Use the Debian build so autoPatchelf can link it to NixOS's WebKitGTK.
    src = prev.fetchurl {
      url = "https://github.com/open-pencil/open-pencil/releases/download/v${version}/OpenPencil_${version}_amd64.deb";
      hash = "sha256-wrJPDGkPm3/bfYYZ4cNItNmMNDkqX7F28Brkgenwd9o=";
    };

    nativeBuildInputs = with prev; [
      autoPatchelfHook
      wrapGAppsHook3
    ];

    buildInputs = with prev; [
      webkitgtk_4_1
      gtk3
      glib
      cairo
      fontconfig
      gdk-pixbuf
      dbus
      libsoup_3
      glib-networking
      stdenv.cc.cc.lib
    ];

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out"
      ar p "$src" data.tar.gz | tar -xz -C "$out" --strip-components=1

      mv "$out/share/applications/OpenPencil.desktop" "$out/share/applications/openpencil.desktop"
      substituteInPlace "$out/share/applications/openpencil.desktop" \
        --replace-fail 'Exec=OpenPencil %U' 'Exec=openpencil-desktop %U'
      substituteInPlace "$out/share/metainfo/net.dannote.open-pencil.metainfo.xml" \
        --replace-fail 'OpenPencil.desktop' 'openpencil.desktop'

      runHook postInstall
    '';

    postFixup = ''
      ln -s OpenPencil "$out/bin/openpencil-desktop"
    '';

    meta = {
      description = "OpenPencil design editor";
      homepage = "https://openpencil.dev";
      license = prev.lib.licenses.mit;
      mainProgram = "openpencil-desktop";
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ prev.lib.sourceTypes.binaryNativeCode ];
    };
  };

in
{
  openpencil-desktop = if prev.stdenv.hostPlatform.isDarwin then macDesktop else linuxDesktop;
  openpencil-tools = prev.buildNpmPackage {
    pname = "openpencil-tools";
    inherit version;
    src = ./openpencil-tools;

    npmDeps = prev.importNpmLock { npmRoot = ./openpencil-tools; };
    npmConfigHook = prev.importNpmLock.npmConfigHook;
    npmInstallFlags = [ "--ignore-scripts" ];
    dontNpmBuild = true;
    nativeBuildInputs = [ prev.makeWrapper ];

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/lib/openpencil-tools"
      cp -R node_modules "$out/lib/openpencil-tools/"

      makeWrapper ${prev.lib.getExe prev.nodejs} "$out/bin/openpencil" \
        --add-flags "$out/lib/openpencil-tools/node_modules/@open-pencil/cli/bin/openpencil.js"
      makeWrapper ${prev.lib.getExe prev.nodejs} "$out/bin/openpencil-mcp" \
        --add-flags "$out/lib/openpencil-tools/node_modules/@open-pencil/mcp/dist/stdio.mjs"
      makeWrapper ${prev.lib.getExe prev.nodejs} "$out/bin/openpencil-mcp-http" \
        --add-flags "$out/lib/openpencil-tools/node_modules/@open-pencil/mcp/dist/index.mjs"

      runHook postInstall
    '';

    meta = {
      description = "OpenPencil CLI and local MCP server";
      homepage = "https://openpencil.dev";
      license = prev.lib.licenses.mit;
      mainProgram = "openpencil";
    };
  };
}
