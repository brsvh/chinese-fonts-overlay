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

  pname = "tanuki-yojo-font";
  version = "1.00";

  meta = {
    description = "Yojo Font childlike Japanese hiragana handwriting font from Tanuki Font";
    homepage = "https://tanukifont.com/yojo-font/";
    license = licenses.tanuki-yojo-font-license;

    longDescription = ''
      Provides Yojo Font from Tanukizamurai (Tanuki Font), a childlike
      Japanese handwriting font featuring three alternate hiragana glyph sets
      mapped across hiragana, full-width katakana, and half-width katakana,
      along with digits and basic symbols.

      Tanukizamurai permits free personal and commercial use, including
      embedding in web pages, games, applications, and PDF documents. Selling
      the font or derivative font files without permission is prohibited, and
      general standalone redistribution is not granted.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-zHjgcHtKPHruGD88eAaindG5lvHau7mnm/bSfTaho4A=";
    url = "https://tanukifont.com/download/yojo_1_00.zip";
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

    fontDir=$out/share/fonts/truetype/tanuki
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" yojo.ttf
    install -Dm444 -t "$docDir" readme.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "ようじょふぉんと";
      embedding = true;
      languages = [
        "aa"
        "ab"
        "af"
        "agr"
        "an"
        "av"
        "ay"
        "ayc"
        "ba"
        "be"
        "bem"
        "bg"
        "bi"
        "br"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "chm"
        "co"
        "crh"
        "cs"
        "csb"
        "cv"
        "cy"
        "da"
        "de"
        "dsb"
        "el"
        "en"
        "eo"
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
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ik"
        "io"
        "is"
        "it"
        "ja"
        "kaa"
        "ki"
        "kj"
        "kk"
        "kl"
        "ku-tr"
        "kum"
        "kv"
        "kwm"
        "ky"
        "la"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mjw"
        "mn-mn"
        "ms"
        "mt"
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
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "rm"
        "rn"
        "ru"
        "rw"
        "sah"
        "sc"
        "se"
        "sel"
        "sg"
        "sh"
        "sk"
        "sl"
        "sma"
        "smj"
        "smn"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "tg"
        "tk"
        "tn"
        "tpi"
        "tr"
        "ts"
        "tt"
        "tyv"
        "uk"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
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
            ようじょふぉんと 仅收录平假名、数字与少量符号（以全/半角片假名码位存放平假名异体），允许免费用于个人及商业用途，包括网页、游戏、应用与 PDF 嵌入；未经许可不得出售字体或派生字体文件，上游未授予一般的单独再分发权限。
          '';

          url = "https://tanukifont.com/yojo-font/";
        }
      ];

      styles = [
        "handwritten"
      ];

      vendor = "tanuki";
    };
  };

  sourceRoot = ".";
}
