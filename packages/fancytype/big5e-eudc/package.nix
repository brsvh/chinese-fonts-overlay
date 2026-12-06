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

  pname = "fancytype-big5e-eudc";
  version = "1.0";

  src = fetchurl {
    hash = "sha256-R2pwdfyvrhSqedDqibLEeVsTJPN0a81XOSssTgisTeI=";
    url = "https://github.com/scott0107000/Big5E-EUDC-Fonts/releases/download/${version}/Fancy-B5E-EUDC-Pack.zip";
  };

  meta = {
    description = "Fancytype Big5-E EUDC Private Use Area fallback fonts";
    homepage = "https://github.com/scott0107000/Big5E-EUDC-Fonts";
    license = licenses.ofl;

    longDescription = ''
      Provides Fancy-B5E-EUDC Hei, Sun, and Kai from Fancytype Foundry,
      three Private Use Area fallback fonts covering Big5-E and Big5-ET
      legacy user-defined characters for displaying historical documents.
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
      Fancy-B5E-EUDC-Hei.ttf \
      Fancy-B5E-EUDC-Kai.ttf \
      Fancy-B5E-EUDC-Sun.ttf
    install -Dm444 -t $out/share/doc/${pname} OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字言 B5E 外字集";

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
