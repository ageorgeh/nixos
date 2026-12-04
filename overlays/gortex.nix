final: prev:

let
  version = "0.64.7";
  tsrsVersion = "0.20.0-ts7.1.0-beta";
in
{
  gortex = prev.stdenvNoCC.mkDerivation {
    pname = "gortex";
    inherit version;

    src = prev.fetchurl {
      url = "https://github.com/zzet/gortex/releases/download/v${version}/gortex_linux_amd64.tar.gz";
      hash = "sha256-XYeJTZ+gnWX460hlfRTdFu1c4Q3VoDB3zHmY+4V0ANQ=";
    };

    sourceRoot = ".";
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      install -Dm755 gortex "$out/bin/gortex"

      runHook postInstall
    '';

    meta = {
      description = "Code intelligence engine that indexes repositories into a knowledge graph";
      homepage = "https://github.com/zzet/gortex";
      mainProgram = "gortex";
      platforms = [ "x86_64-linux" ];
    };
  };

  tsrs = prev.stdenvNoCC.mkDerivation {
    pname = "tsrs";
    version = tsrsVersion;

    src = prev.fetchurl {
      url = "https://registry.npmjs.org/@tsrs/linux-x64-gnu/-/linux-x64-gnu-${tsrsVersion}.tgz";
      hash = "sha512-jlhJSrO9lxNh0TF5EU1i+Frok5sRWsBvCuQhmdqMZKIN2pSHsDZl3CSmKUsJ4tNr50np9USCPpkkxwby2Eiqhg==";
    };

    nativeBuildInputs = [
      prev.autoPatchelfHook
      prev.versionCheckHook
    ];
    buildInputs = [ prev.stdenv.cc.cc.lib ];
    dontBuild = true;
    doInstallCheck = true;

    installPhase = ''
      runHook preInstall

      install -Dm755 tsrs "$out/lib/tsrs/tsrs"
      install -m644 lib*.d.ts "$out/lib/tsrs"
      install -Dm644 LICENSE NOTICE.txt -t "$out/share/licenses/tsrs"
      mkdir -p "$out/bin"
      ln -s ../lib/tsrs/tsrs "$out/bin/tsrs"

      runHook postInstall
    '';

    meta = {
      description = "TypeScript compiler and language server written in Rust";
      homepage = "https://github.com/oxc-project/tsrs";
      license = prev.lib.licenses.asl20;
      mainProgram = "tsrs";
      platforms = [ "x86_64-linux" ];
    };
  };
}
