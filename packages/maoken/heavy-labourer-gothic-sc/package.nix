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

  pname = "maoken-heavy-labourer-gothic-sc";
  version = "1.001";

  src = fetchurl {
    hash = "sha256-dqY5ltqiDkk9S80cHuh1S4oVMAq+kEQS4wrJxjGl6Js=";
    url = "https://github.com/maoken-fonts/maoken-heavy-labourer/releases/download/v${version}/MaokenHeavyLabourerSC-Gothic-Regular.otf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-m0NkJQ5Ri7RK7l19Chn5mBxshFdq/H0Hflcm2wtttHk=";
    url = "https://raw.githubusercontent.com/maoken-fonts/maoken-heavy-labourer/v${version}/LICENSE.txt";
  };

  meta = {
    description = "Maoken Heavy Labourer Gothic SC Simplified Chinese font";
    homepage = "https://github.com/maoken-fonts/maoken-heavy-labourer";
    license = licenses.ofl;

    longDescription = ''
      Provides Maoken Heavy Labourer Gothic SC, the Simplified Chinese
      regional edition of the extra-heavy display sans-serif font from
      Maoken Fonts.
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
    install -Dm444 ${src} $fontDir/MaokenHeavyLabourerSC-Gothic-Regular.otf
    install -Dm444 ${licenseSrc} $docDir/LICENSE.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "猫啃网扛重族黑体 SC";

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
        "ki"
        "kj"
        "kum"
        "kwm"
        "lb"
        "li"
        "lij"
        "mg"
        "mhr"
        "miq"
        "mjw"
        "ms"
        "na"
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
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "hei"
        "sans"
      ];

      vendor = "maoken";
    };
  };
}
