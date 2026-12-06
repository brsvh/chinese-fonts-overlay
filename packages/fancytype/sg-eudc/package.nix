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

  pname = "fancytype-sg-eudc";
  version = "1.11";

  src = fetchurl {
    hash = "sha256-gPrMMsJWJbC6kyGoHMjwzApE/pRmXkOAML+XvlJBuhE=";
    url = "https://github.com/scott0107000/SG-EUDC-Fonts/releases/download/${version}/Fancy-SG-EUDC-Hei.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-v6SykmYG5UkWIHpODT3JoXLPiUZodHZk5vnDasLk8Ag=";
    url = "https://github.com/scott0107000/SG-EUDC-Fonts/releases/download/${version}/OFL.txt";
  };

  meta = {
    description = "Fancytype SG EUDC and GBK Private Use Area fallback font";
    homepage = "https://github.com/scott0107000/SG-EUDC-Fonts";
    license = licenses.ofl;

    longDescription = ''
      Provides Fancy-SG-EUDC Hei from Fancytype Foundry, a Private Use
      Area fallback sans-serif font covering Sogou IME custom characters
      and GBK private-use characters for displaying legacy documents.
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

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/fancytype
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/Fancy-SG-EUDC-Hei.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "字言 SG 自造字外字集";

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
        "sans"
      ];

      vendor = "fancytype";
    };
  };
}
