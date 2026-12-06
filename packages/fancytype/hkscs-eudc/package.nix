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

  pname = "fancytype-hkscs-eudc";
  version = "1.0";

  src = fetchurl {
    hash = "sha256-QStdG/f6xnZtf5BH1W/pLuk5L/cglUuCS7BVeSgRD4A=";
    url = "https://github.com/scott0107000/HKSCS-EUDC-Fonts/releases/download/${version}/Fancy-HKSCS-EUDC-Pack.zip";
  };

  meta = {
    description = "Fancytype HKSCS EUDC Private Use Area fallback fonts";
    homepage = "https://github.com/scott0107000/HKSCS-EUDC-Fonts";
    license = licenses.ofl;

    longDescription = ''
      Provides Fancy-HKSCS-EUDC Hei, Sun, and Kai from Fancytype
      Foundry, three Private Use Area fallback fonts covering legacy
      HKSCS and Big5-ET user-defined characters for displaying
      historical Hong Kong documents.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/fancytype \
      Fancy-HKSCS-EUDC-Hei.ttf \
      Fancy-HKSCS-EUDC-Kai.ttf \
      Fancy-HKSCS-EUDC-Sun.ttf
    install -Dm444 -t $out/share/doc/${pname} OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字言 HKSCS 外字集";

      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "hei"
        "kai"
        "sans"
        "serif"
        "song"
      ];

      vendor = "fancytype";
    };
  };
}
