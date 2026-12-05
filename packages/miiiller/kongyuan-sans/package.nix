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

  pname = "miiiller-kongyuan-sans";
  version = "1.001-unstable-2024-03-17";

  lightSrc = fetchurl {
    hash = "sha256-hSCAh7Q+Sc7un/55K4HcdY8UX/OxQhuHkELcfdGptko=";
    name = "kongyuan-sans-l.zip";
    url = "https://raw.githubusercontent.com/Miiiller/Kongyuan-Sans/68cb188cb5c6615d35ce9ddd15a3091861ec1879/Kongyuan%20Sans%20L.zip";
  };

  mediumSrc = fetchurl {
    hash = "sha256-HhhRCPowJ7pjnFkI1bx33yXqcqno9Zsthe2Bmtv0S5U=";
    name = "kongyuan-sans-m.zip";
    url = "https://raw.githubusercontent.com/Miiiller/Kongyuan-Sans/68cb188cb5c6615d35ce9ddd15a3091861ec1879/Kongyuan%20Sans%20M.zip";
  };

  regularSrc = fetchurl {
    hash = "sha256-7xH7ynbz/zgk2+YZBLIvuEOXD4A0icESIgI54HmL+NA=";
    name = "kongyuan-sans-r.zip";
    url = "https://raw.githubusercontent.com/Miiiller/Kongyuan-Sans/68cb188cb5c6615d35ce9ddd15a3091861ec1879/Kongyuan%20Sans%20R.zip";
  };

  meta = {
    description = "Kongyuan Sans outlined Chinese sans-serif font family from Miiiller";
    homepage = "https://github.com/Miiiller/Kongyuan-Sans";
    license = licenses.ofl;

    longDescription = ''
      Provides Kongyuan Sans from Miiiller, an outlined derivative of Source
      Han Sans Heavy created for applications that lack native hollow-text
      rendering. Includes the L, R, and M OpenType weights with broad
      Simplified and Traditional Chinese coverage.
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
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/opentype/miiiller
    install -Dm444 -t "$fontDir" \
      "Kongyuan Sans L.otf" \
      "Kongyuan Sans M.otf" \
      "Kongyuan Sans R.otf"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "空源黑体";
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
        "cmn"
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
        "gn"
        "gv"
        "hak"
        "ho"
        "ht"
        "ia"
        "id"
        "ie"
        "ig"
        "io"
        "is"
        "it"
        "ja"
        "ki"
        "kj"
        "ko"
        "kum"
        "kwm"
        "lb"
        "li"
        "lij"
        "lzh"
        "mg"
        "mhr"
        "miq"
        "mjw"
        "ms"
        "na"
        "nan"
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
        "yue"
        "yuw"
        "za"
        "zh-cn"
        "zh-hk"
        "zh-mo"
        "zh-sg"
        "zh-tw"
        "zu"
      ];
      licenseCost = "free";

      styles = [
        "art"
        "hei"
        "sans"
      ];

      vendor = "miiiller";
    };
  };

  sourceRoot = ".";

  srcs = [
    lightSrc
    mediumSrc
    regularSrc
  ];
}
