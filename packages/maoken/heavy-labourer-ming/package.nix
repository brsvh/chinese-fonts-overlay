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

  pname = "maoken-heavy-labourer-ming";
  version = "1.001";

  src = fetchurl {
    hash = "sha256-JMu2y6TR278QwBm56knt9g52hN2Qk7ToWOJ3QpmFqz8=";
    url = "https://github.com/maoken-fonts/maoken-heavy-labourer/releases/download/v${version}/MaokenHeavyLabourer-Ming-Regular.otf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-m0NkJQ5Ri7RK7l19Chn5mBxshFdq/H0Hflcm2wtttHk=";
    url = "https://raw.githubusercontent.com/maoken-fonts/maoken-heavy-labourer/v${version}/LICENSE.txt";
  };

  meta = {
    description = "Maoken Heavy Labourer Ming extra-heavy CJK serif font";
    homepage = "https://github.com/maoken-fonts/maoken-heavy-labourer";
    license = licenses.ofl;

    longDescription = ''
      Provides Maoken Heavy Labourer Ming, an extra-heavy display serif
      font derived from Source Han Serif by Maoken Fonts.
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

    fontDir=$out/share/fonts/opentype/maoken
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/MaokenHeavyLabourer-Ming-Regular.otf
    install -Dm444 ${licenseSrc} $docDir/LICENSE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "猫啃网扛重族明体";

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
        "zh-tw"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "serif"
        "song"
      ];

      vendor = "maoken";
    };
  };
}
