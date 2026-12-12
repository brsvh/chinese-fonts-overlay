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

  pname = "hangeuljaemin";
  version = "4.000";

  src = fetchurl {
    hash = "sha256-7EJVEKzfMOovFiXlbOcJfGlwRvOfeRSp8/5ysvsmYxs=";
    url = "https://cdn.font.co.kr/foncoimage/download/Hangeuljaemin4-Regular.zip";
  };

  meta = {
    description = "Hangeuljaemin 4.0 multilingual brush calligraphy OpenType font";
    homepage = "https://font.co.kr/collection/sub?family_idx=10658";
    license =
      licenses.yoondesign-hangeuljaemin-license;

    longDescription = ''
      Provides Hangeuljaemin 4.0 Regular (OTF), a brush calligraphy font
      based on the 1908 Daehan Hospital Imperial Edict, developed by Park
      Jae-gahb and Kim Min and distributed by YoonDesign with Hangul,
      hanja, Simplified and Traditional Chinese, and Japanese kana support.

      Although the YoonDesign page labels Hangeuljaemin 4.0 as OFL, it
      explicitly reserves distribution rights exclusively to YoonDesign,
      prohibits redistribution or sale of the font files, and requires a
      separate contract for font embedding.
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

    install -Dm444 -t $out/share/fonts/opentype/yoondesign \
      Hangeuljaemin4-Regular.otf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "한글재민체 4.0";
      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "ja"
        "kj"
        "ko"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
        "sm"
        "sn"
        "ss"
        "st"
        "sw"
        "to"
        "ts"
        "uz"
        "xh"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "important";

          text = ''
            虽然 YoonDesign（FONCO）页面标称本字体为 OFL，但同一页面明确限制分发权仅归 YoonDesign 所有、禁止对字体文件（TTF／OTF）进行再分发及销售，且字体嵌入（임베딩）须另行签约。

            因此本包不按自由开源 OFL 处理，标记为非自由、不可再分发且不开放嵌入式使用；如需分发或嵌入请联系 YoonDesign 另行协商授权。
          '';

          url = "https://font.co.kr/collection/sub?family_idx=10658";
        }
      ];

      styles = [
        "cal"
        "kai"
      ];

      vendor = "yoondesign";
    };
  };
}
