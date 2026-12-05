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

  pname = "tanuki-ingress-glyphabet";
  version = "1.00";

  meta = {
    description = "Ingress Glyphabet symbol font from Tanuki Font";
    homepage = "https://tanukifont.com/ingress-glyphabet/";
    license =
      licenses.tanuki-ingress-glyphabet-license;

    longDescription = ''
      Provides Ingress Glyphabet from Tanukizamurai (Tanuki Font), an
      OpenType symbol font reproducing the hexagonal glyph alphabet from
      the game Ingress.

      Tanukizamurai permits free personal and commercial use, including
      embedding in web pages, games, applications, and PDF documents. Selling
      the font file without permission is prohibited, and general standalone
      redistribution is not granted.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-THLVHhE7fE8j+XuqPe0PUfmYNsSAqdHry9vgKaHaaRY=";
    url = "https://tanukifont.com/download/glyphabet_1_00.zip";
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
    install -Dm444 -t "$fontDir" glyphabet.otf
    install -Dm444 -t "$docDir" readme.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Ingress Glyphabet";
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
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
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
            Ingress Glyphabet 允许免费用于个人及商业用途，包括网页、游戏、应用与 PDF 嵌入；未经许可不得出售字体文件，上游未授予一般的单独再分发权限。
          '';

          url = "https://tanukifont.com/ingress-glyphabet/";
        }
      ];

      styles = [
        "symbol"
      ];

      vendor = "tanuki";
    };
  };

  sourceRoot = ".";
}
