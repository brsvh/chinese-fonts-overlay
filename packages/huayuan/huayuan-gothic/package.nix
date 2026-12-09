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

  pname = "huayuan-huayuan-gothic";
  version = "0.014";

  regularSrc = fetchurl {
    hash = "sha256-bM3qoWWRjvi3tOFj0pBtAb8WIvPrf0zIBmweYAoVE1o=";
    url = "https://github.com/lapomme/huayuan/releases/download/v${version}/Huayuan.Gothic.Regular.ttf";
  };

  boldSrc = fetchurl {
    hash = "sha256-gXPrli60cg//N4C9j+MExc9/4VxQfnnwyFkryjoIL8U=";
    url = "https://github.com/lapomme/huayuan/releases/download/v${version}/Huayuan.Gothic.Bold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-KwiP8CzjCpvBbKfbZp3LmlNA82RJM4s4pMN3RX0HG5o=";
    url = "https://raw.githubusercontent.com/lapomme/huayuan/v${version}/LICENCE.txt";
  };

  meta = {
    description = "Huayuan Gothic Chinese sans-serif fonts";
    homepage = "https://github.com/lapomme/huayuan";
    license = licenses.ofl;

    longDescription = ''
      Provides Huayuan Gothic in Regular and Bold weights, a Chinese
      sans-serif font family derived from M+ Fonts by Kevin Wu.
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

  dontUnpack = true;

  srcs = [
    regularSrc
    boldSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/huayuan
    docDir=$out/share/doc/${pname}
    install -Dm444 ${regularSrc} $fontDir/Huayuan.Gothic.Regular.ttf
    install -Dm444 ${boldSrc} $fontDir/Huayuan.Gothic.Bold.ttf
    install -Dm444 ${licenseSrc} $docDir/LICENCE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "桦源黑体";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "bin"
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
        "haw"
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
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "to"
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
        "hei"
        "sans"
      ];

      vendor = "huayuan";
    };
  };
}
