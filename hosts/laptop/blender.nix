{
  stdenvNoCC,
  fetchurl,
  undmg,
  makeWrapper,
}:

# Use Blender's native Apple Silicon bundle with its Metal kernels.
stdenvNoCC.mkDerivation rec {
  pname = "blender";
  version = "5.3.1";
  src = fetchurl {
    url = "https://download.blender.org/release/Blender5.3/blender-${version}-macos-arm64.dmg";
    hash = "sha256-BgM/i1eofcKc2TrQBGy5uKq/3MfwNBS/MdZSZw2nKI8=";
  };
  nativeBuildInputs = [
    undmg
    makeWrapper
  ];
  sourceRoot = ".";
  dontFixup = true;
  installPhase = ''
    mkdir -p "$out/Applications"
    cp -R Blender.app "$out/Applications/"
    makeWrapper "$out/Applications/Blender.app/Contents/MacOS/Blender" "$out/bin/blender"
  '';
  meta.platforms = [ "aarch64-darwin" ];
}
