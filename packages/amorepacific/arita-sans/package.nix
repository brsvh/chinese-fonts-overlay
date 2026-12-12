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

  pname = "arita-sans";
  version = "1.000";

  src = fetchurl {
    hash = "sha256-7bwItVPkrrUMZWAT7opszT28xtqS3hJSmAXc7k4W1MI=";
    url = "https://www.apgroup.com/int/en/resource/attach/dam/about-us/visual-identity/Arita_Sans_LTN.zip";
  };

  meta = {
    description = "Arita Sans Latin humanist sans-serif TrueType font family from AMOREPACIFIC";
    homepage = "https://www.apgroup.com/int/en/about-us/visual-identity/arita-typeface/arita-typeface.html";
    license = licenses.amorepacific-arita-license;

    longDescription = ''
      Provides Arita Sans LTN in Thin, Light, Medium, SemiBold, and Bold
      TrueType weights, a Latin humanist sans-serif font family designed by
      Peter Verheul under the creative direction of Ahn Sang-soo and Michel
      de Boer for AMOREPACIFIC.

      The AMOREPACIFIC Arita font license makes the typeface available free
      of charge for everyday and business use, while historical terms
      prohibit modifying or selling the font files and using them in CI/BI
      marks or commercial product packaging. Because the current official
      page omits explicit redistribution terms, this package is marked
      non-redistributable.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/amorepacific \
      "Arita Sans LTN"/AritaSansLTN-*.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Arita Sans";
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
          level = "note";

          text = ''
            爱茉莉太平洋（AMOREPACIFIC）官网声明 Arita 系列字体向公众免费开放使用；历史条款曾限制不得修改或收费售卖字体文件，亦不得用于企业 CI／BI 标识或销售商品包装。

            因当前官网及字体压缩包内未附带完整许可全文，本包保守标记为不可再分发且不默认开放嵌入式使用；正式商用或嵌入前请向爱茉莉太平洋核实最新条款。
          '';

          url = "https://www.apgroup.com/int/en/about-us/visual-identity/arita-typeface/arita-typeface.html";
        }
      ];

      styles = [
        "sans"
      ];

      vendor = "amorepacific";
    };
  };
}
