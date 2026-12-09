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

  pname = "maoken-fengyasong";
  version = "1.30";

  src = fetchurl {
    hash = "sha256-v4Mx254qS38W+B3iokuq434mGfuq0FmeayuHIqKrfdI=";
    url = "https://github.com/maoken-fonts/fengyasong/releases/download/v${version}/MaoKenWangFengYaSong.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-Jvh6chHRC4q1jiR5NNJTry9oWwIQq1G1jNITsB/MzbQ=";
    url = "https://raw.githubusercontent.com/maoken-fonts/fengyasong/v${version}/OFL.txt";
  };

  meta = {
    description = "MaoKenWang FengYaSong traditional-styled Chinese serif font";
    homepage = "https://github.com/maoken-fonts/fengyasong";
    license = licenses.ofl;

    longDescription = ''
      Provides MaoKenWang FengYaSong, an open-source Chinese serif font
      originally created by XinYuGong and maintained by the Maoken Fonts
      community.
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

    fontDir=$out/share/fonts/truetype/maoken
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/MaoKenWangFengYaSong.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "猫啃网风雅宋";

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

      vendor = "maoken";
    };
  };
}
