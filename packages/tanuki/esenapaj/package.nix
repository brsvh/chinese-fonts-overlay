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

  pname = "tanuki-esenapaj";
  version = "1.01";

  meta = {
    description = "esenapaJ parody pseudo-Chinese Japanese display font from Tanuki Font";
    homepage = "https://tanukifont.com/esenapaj/";
    license = licenses.ofl;

    longDescription = ''
      Provides esenapaJ from Tanukizamurai (Tanuki Font), a novelty Japanese
      sans-serif font derived from Source Han Sans Traditional Chinese Regular
      that deliberately substitutes Chinese-style kanji forms and distorted
      kana for comedic pseudo-Japanese signage effects.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-8FUw5BcUke10Dw60oihZVJPNnoP0gsMMJZq3GisBEPY=";
    url = "https://tanukifont.com/download/esenapaJ_1_01.zip";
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

    fontDir=$out/share/fonts/opentype/tanuki
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" esenapaj.otf
    install -Dm444 -t "$docDir" \
      "SIL OPEN FONT LICENSE Version 1.1.txt" \
      readme.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "エセナパＪ";
      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ch"
        "co"
        "da"
        "de"
        "en"
        "es"
        "et"
        "eu"
        "fi"
        "fil"
        "fj"
        "fo"
        "fr"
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
        "ja"
        "kj"
        "kum"
        "kwm"
        "lb"
        "li"
        "lij"
        "mfe"
        "mg"
        "mhr"
        "mjw"
        "ms"
        "nb"
        "nds"
        "ng"
        "nl"
        "nn"
        "no"
        "nr"
        "nso"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pt"
        "rm"
        "rn"
        "ru"
        "rw"
        "sc"
        "sel"
        "sg"
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
        "to"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
        "vot"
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
        "art"
        "hei"
        "sans"
      ];

      vendor = "tanuki";
    };
  };

  sourceRoot = ".";
}
