{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "lingdong-rhyme-grass";
  version = "0.0";

  meta = {
    description = "Rhyme Grass Ming Dynasty cursive Chinese calligraphy font from LingDong Huang";

    homepage = [
      "https://github.com/LingDong-/rhyme-grass-font"
      "https://rg-font.netlify.app/"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Rhyme Grass from LingDong Huang, a historical Chinese cursive
      (grass script) typeface extracted from the Ming Dynasty calligraphy
      dictionary Caoyun Bianti and expanded with variant mappings and IDS
      composition. Covers over 18,000 Chinese characters while preserving
      woodblock-printed textures.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-bcRkMFAK9Xqt+4bTbo8oBKxLFeI1WV6QumysSU5k40c=";
    url = "https://github.com/LingDong-/rhyme-grass-font/releases/download/v${version}/Rhyme-Grass-G.ttf.zip";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/lingdong
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" Rhyme-Grass-G.ttf
    install -Dm444 -t "$docDir" LICENSE

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "韻草";
      languages = [ ];
      licenseCost = "free";

      styles = [
        "cal"
      ];

      vendor = "lingdong";
    };
  };

  sourceRoot = ".";
}
