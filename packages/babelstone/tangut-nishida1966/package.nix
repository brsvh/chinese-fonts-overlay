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

  pname = "babelstone-tangut-nishida1966";
  version = "1.00";

  meta = {
    description = "BabelStone Tangut Nishida1966 public-domain PUA Tangut scan font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/TangutScan.html"
    ];

    license = licenses.publicDomain;

    longDescription = ''
      Provides BabelStone Tangut Nishida1966 from BabelStone, a public-domain
      Private Use Area scan font covering 3,548 Tangut characters from Nishida
      Tatsuo's 1966 Small Dictionary of Tangut.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-ZrCEhqUjWmzmUWx2dkZKavmqcqDkNjYfttbk33m789g=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneTangutNishida1966.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneTangutNishida1966.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Tangut Nishida1966";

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
        "handwritten"
      ];

      vendor = "babelstone";
    };
  };
}
