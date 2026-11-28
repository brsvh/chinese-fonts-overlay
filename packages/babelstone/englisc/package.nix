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

  pname = "babelstone-englisc";
  version = "1.000";

  licenseSrc = fetchurl {
    hash = "sha256-0rG25OkgGDLpTm+SMbbDJIjLduowxO+Cyj+sNewvC2Y=";
    url = "https://www.babelstone.co.uk/Fonts/BabelStoneOFL.txt";
  };

  meta = {
    description = "BabelStone Englisc Insular Old English Latin serif font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Englisc.html"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides BabelStone Englisc from BabelStone, an Insular-style Latin serif
      font designed for typesetting Old English texts.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-LbOx3ayWsqOROvr59agPwW2XmSqDDQ+jIISeaHYZjbc=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneEnglisc.ttf";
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

    fontDir=$out/share/fonts/truetype/babelstone
    docDir=$out/share/doc/${pname}
    install -Dm444 $src "$fontDir/BabelStoneEnglisc.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Englisc";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "br"
        "ch"
        "da"
        "de"
        "en"
        "es"
        "eu"
        "fil"
        "fj"
        "fo"
        "fur"
        "fy"
        "gd"
        "gl"
        "gv"
        "ho"
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "kj"
        "kw"
        "kwm"
        "lb"
        "li"
        "lij"
        "mg"
        "mjw"
        "ms"
        "nb"
        "nds"
        "ng"
        "nhn"
        "niu"
        "nl"
        "nn"
        "no"
        "nr"
        "oc"
        "om"
        "pap-an"
        "pap-aw"
        "pt"
        "rm"
        "rn"
        "rw"
        "sc"
        "sg"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
        "wa"
        "wae"
        "xh"
        "yap"
        "yuw"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "serif"
      ];

      vendor = "babelstone";
    };
  };
}
