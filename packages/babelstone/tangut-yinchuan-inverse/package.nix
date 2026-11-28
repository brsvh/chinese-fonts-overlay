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

  pname = "babelstone-tangut-yinchuan-inverse";
  version = "16.004";

  meta = {
    description = "Tangut Yinchuan Inverse white-on-black Unicode Tangut font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Yinchuan.html"
    ];

    license =
      licenses.babelstone-tangut-yinchuan-license;

    longDescription = ''
      Provides Tangut Yinchuan Inverse, the white-on-black inverted glyph
      edition of Tangut Yinchuan (Prof. Jing Yongshi, Andrew West, and Michael
      Everson). Free to download and use with attribution in publications;
      modification, sale, and for-profit redistribution are prohibited.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-e7DoTigyQxEyR9HuF3SCntGUWiUI/UzzFAVuja8e9X8=";
    url = "https://www.babelstone.co.uk/Fonts/Download/TangutYinchuanInverse.ttf";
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
    install -Dm444 $src "$fontDir/TangutYinchuanInverse.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Tangut Yinchuan Inverse（唐兀银川白文）";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "bin"
        "br"
        "ch"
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
        "ig"
        "io"
        "is"
        "it"
        "ki"
        "kj"
        "kwm"
        "lb"
        "lg"
        "li"
        "lij"
        "ln"
        "mg"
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
        "nso"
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
        "tn"
        "tpi"
        "ts"
        "txg"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wo"
        "xh"
        "yap"
        "yuw"
        "za"
        "zu"
      ];

      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "warning";

          text = ''
            本字体经北方民族大学景永时教授授权免费下载与使用，景永时教授保留字体版权；禁止未经版权人明确许可修改、出售或以营利为目的再分发本字体。若用于出版物，上游要求致谢景永时教授的字体版权。本包保守标记为不可再分发。
          '';

          url = "https://www.babelstone.co.uk/Fonts/Yinchuan.html";
        }
      ];

      styles = [
        "art"
        "serif"
        "song"
      ];

      vendor = "babelstone";
    };
  };
}
