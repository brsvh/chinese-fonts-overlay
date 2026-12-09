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

  pname = "cubic11-cubic-11";
  version = "1.500";

  src = fetchurl {
    hash = "sha256-AZP18DNhJJbfa0Xukqw7M1vGpaJP+V2lXKh7M+V9z2I=";
    url = "https://raw.githubusercontent.com/ACh-K/Cubic-11/v${version}/fonts/ttf/Cubic_11.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-K25ZOOXP+gueGDvQX4w2PhdOfr7RoFVuKFX9Fwf6IYg=";
    url = "https://raw.githubusercontent.com/ACh-K/Cubic-11/v${version}/OFL.txt";
  };

  meta = {
    description = "Cubic 11 11x11 Traditional Chinese pixel font";
    homepage = "https://github.com/ACh-K/Cubic-11";
    license = licenses.ofl;

    longDescription = ''
      Provides Cubic 11, an open-source 11x11 Traditional Chinese
      bitmap-style TrueType font derived from M+ bitmap fonts by ACh-K and
      contributors.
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

    fontDir=$out/share/fonts/truetype/cubic11
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/Cubic_11.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "俐方體 11 號";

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
        "ja"
        "kj"
        "kum"
        "kwm"
        "lb"
        "li"
        "lij"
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
        "art"
        "sans"
      ];

      vendor = "cubic11";
    };
  };
}
