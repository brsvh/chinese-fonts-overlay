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

  pname = "tanuki-tanuei-kaku-pop";
  version = "1.00";

  meta = {
    description = "Tanuei Kaku Pop Japanese display kana and Latin font from Tanuki Font";
    homepage = "https://tanukifont.com/tanuei-kaku-pop/";
    license = licenses.tanuki-tanuei-kaku-pop-license;

    longDescription = ''
      Provides Tanuei Kaku Pop from Tanukizamurai (Tanuki Font), a bold
      angular pop-art Japanese display font for kana, Latin letters, digits,
      and symbols, featuring contextual alternating overlap (calt) as well as
      a non-overlapping variant. Kanji characters are not included.

      Tanukizamurai permits free personal and commercial use, including web
      font conversion, subsetting, and embedding in games, applications, and
      PDFs. Distributing derivative fonts or redistributing and selling the
      standalone font files are prohibited.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-M/xvoqORVuyJkkzRJjjPOZ4adVn9xSMy4VMDxU90S6g=";
    url = "https://tanukifont.com/download/TanueiKakuPop_1_00.zip";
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
    install -Dm444 -t "$fontDir" \
      TanueiKakuPop.otf \
      "Version without overlap function/TanueiKakuPop-NoLap.otf"
    install -Dm444 -t "$docDir" readme.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "たぬえいカクポップタイ";
      embedding = true;
      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "br"
        "ch"
        "co"
        "cy"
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
        "hu"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "ja"
        "kj"
        "kwm"
        "lb"
        "li"
        "lij"
        "mfe"
        "mg"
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
        "ny"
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
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "warning";

          text = ''
            たぬえいカクポップタイ 当前不含汉字，允许免费用于个人及商业用途，包括网页字体转换、子集化以及游戏、应用与 PDF 嵌入；禁止分发修改后的派生字体，也禁止单独分发或出售字体文件。
          '';

          url = "https://tanukifont.com/tanuei-kaku-pop/";
        }
      ];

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
