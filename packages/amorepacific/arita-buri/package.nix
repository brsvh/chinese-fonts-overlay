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

  pname = "arita-buri";
  version = "1.000";

  src = fetchurl {
    hash = "sha256-e9YJBqSBUvZOWaKLPwrYnH7T0khgGZYlX0Y2NEaoEN8=";
    url = "https://www.apgroup.com/int/en/resource/attach/dam/about-us/visual-identity/Arita_Buri_KR.zip";
  };

  meta = {
    description = "Arita Buri Korean serif TrueType font family from AMOREPACIFIC";
    homepage = "https://www.apgroup.com/int/ko/about-us/visual-identity/arita-typeface/arita-typeface.html";
    license = licenses.amorepacific-arita-license;

    longDescription = ''
      Provides Arita Buri KR in HairLine, Light, Medium, SemiBold, and Bold
      TrueType weights, a Korean body serif font family published by
      AMOREPACIFIC and designed by Ahn Sang-soo, Han Jae-joon, and Ryu
      Yang-hee.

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
      "Arita Buri KR"/AritaBuriKR-*.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "아리따 부리";
      languages = [
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "ko"
        "kum"
        "kwm"
        "lg"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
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

          url = "https://www.apgroup.com/int/ko/about-us/visual-identity/arita-typeface/arita-typeface.html";
        }
      ];

      styles = [
        "serif"
        "song"
      ];

      vendor = "amorepacific";
    };
  };
}
