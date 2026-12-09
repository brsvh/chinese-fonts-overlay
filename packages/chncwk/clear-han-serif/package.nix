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

  pname = "chncwk-clear-han-serif";
  version = "0-unstable-2023-11-30";
  rev = "b61ea0844206c2f7b8b49ddfb028d0552d9f8f88";

  src = fetchurl {
    hash = "sha256-zhKJblgPbtnKf0hi3CkX0mkDLvmS4REwryz3Vml9EoA=";
    url = "https://raw.githubusercontent.com/izfsk-ium/Clear-Han-Serif/${rev}/Clear-Han-Serif.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-fxjsHrtrUOPtD3Syxh8luNfNaeQ/TeZumRvP08QZqLs=";
    url = "https://raw.githubusercontent.com/izfsk-ium/Clear-Han-Serif/${rev}/LICENSE.txt";
  };

  meta = {
    description = "Clear Han Serif screen-optimized Chinese serif font";
    homepage = "https://github.com/izfsk-ium/Clear-Han-Serif";
    license = licenses.ofl;

    longDescription = ''
      Provides Clear Han Serif (PingXian ZhenSong), a screen-optimized
      Chinese serif font originally created by chncwk and maintained by
      izfsk-ium.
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

    fontDir=$out/share/fonts/truetype/chncwk
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/Clear-Han-Serif.ttf
    install -Dm444 ${licenseSrc} $docDir/LICENSE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "屏显臻宋";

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
        "ki"
        "kj"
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
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "serif"
        "song"
      ];

      vendor = "chncwk";
    };
  };
}
