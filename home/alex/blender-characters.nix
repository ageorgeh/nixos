{
  fetchurl,
  runCommand,
  unzip,
}:
let
  # Blender ships Rigify. The other add-ons are loaded for the current
  # Blender process, so a build never changes the artist's saved preferences.
  mpfb = fetchurl {
    url = "https://extensions.blender.org/download/sha256:c075b3e9b94b8e5556a5f03f4653602d02ea306de08126e8f55ed6dee28a2dad/add-on-mpfb-v2.0.18.zip";
    hash = "sha256-wHWz6blLjlVWpfA/RlNgLQLqMG3ggSbo9V7W3uKKLa0=";
  };
  handPosing = fetchurl {
    url = "https://extensions.blender.org/download/sha256:7d97fa34df99a65b94bfb08bbcbddc8d921a3f7c5403b1376783269c03b909ce/add-on-hand-posing-v0.1.1.zip";
    hash = "sha256-fZf6NN+ZpluUv7CLvL3cjZIaP3xUA7E3Z4MmnAO5Cc4=";
  };
  systemAssets = fetchurl {
    urls = [
      "https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip"
      "https://files2.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip"
    ];
    hash = "sha256-tUISeo4lVHx8KcGfLR0q25pmTIA5bs1pQJXbyAKKAQc=";
  };
in
runCommand "blender-characters" { nativeBuildInputs = [ unzip ]; } ''
  mkdir -p "$out/addons" "$out/wardrobe"
  unzip -q ${mpfb} -d "$out/addons/mpfb"
  unzip -q ${handPosing} -d "$out/addons/hand_posing"
  unzip -q ${systemAssets} -x 'skins/*' -d "$out/wardrobe"

  test -f "$out/addons/mpfb/blender_manifest.toml"
  test -f "$out/addons/hand_posing/blender_manifest.toml"
  test -f "$out/wardrobe/clothes/male_casualsuit01/male_casualsuit01.mhclo"
''
