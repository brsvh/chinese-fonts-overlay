{
  fetchurl,
  lib,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "lingdong-tk-fangsong";
  version = "0.0.1-unstable-2021-09-12";

  meta = {
    description = "tkFangSong experimental woodblock-inspired Fangsong font from LingDong Huang";
    homepage = "https://github.com/LingDong-/tk-fangsong-font";
    license = licenses.ofl;

    longDescription = ''
      Provides tkFangSong from LingDong Huang, an experimental Fangsong-style
      Chinese typeface generated with skeleton tracing and pix2pix from
      cwTeXFangSong. Optimized for vertical typesetting with centroid
      alignment and woodblock-inspired textures across roughly 13,000 mostly
      Traditional Chinese glyphs.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-pSuZgUnFDtvc6xm25Ohdgbzms3BkqmpYhFTWdYZky5c=";
    url = "https://raw.githubusercontent.com/LingDong-/tk-fangsong-font/5f3aa1dd31e88f193bf88e2c34aee1930e84c540/dist/tkFangSong.ttf";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm444 "$src" \
      "$out/share/fonts/truetype/lingdong/tkFangSong.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "剔骨仿宋";
      languages = [ ];
      licenseCost = "free";

      styles = [
        "fangsong"
        "serif"
      ];

      vendor = "lingdong";
    };
  };
}
