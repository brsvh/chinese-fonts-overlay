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

  pname = "fontdasu-yokosuka-block";
  version = "1.600";

  meta = {
    description = "Yokosuka Block Japanese kana display font from FONTDASU";

    homepage = [
      "https://fontdasu.com/179"
    ];

    license =
      licenses.fontdasu-yokosuka-block-license;

    longDescription = ''
      Provides Yokosuka Block Regular from FONTDASU (Tadano Bonji), an
      angular Japanese kana block display OpenType font designed to pair
      with athletic jersey-style Latin block lettering.

      The FONTDASU Yokosuka Block terms permit free personal and commercial
      use across print, web, video, and logo design without reporting.
      Redistributing or reselling the font file and registering trademarks
      with the font are prohibited.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
  };

  src = fetchurl {
    hash = "sha256-jyvcTETfhqJW8ojknXYoN6GKiF98Cvk7/YPsll+16a8=";
    url = "https://fontdasu.com/download/yokosukablock.zip";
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

    fontDir=$out/share/fonts/opentype/fontdasu
    install -Dm444 YokosukaBlock-Regular.otf "$fontDir/YokosukaBlock-Regular.otf"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "ヨコスカブロック";
      languages = [ ];
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "warning";

          text = ''
            本字体可免费用于个人与商业用途（广告、印刷、网页、视频、标志等），无需报备；随包说明禁止字体文件二次分发与转卖，官网另禁止单独出售字体与商标注册。
          '';

          url = "https://fontdasu.com/179";
        }
        {
          level = "note";

          text = ''
            本字体仅收录日文假名，不包含英文字母、数字与汉字，上游建议与块状西文字体混排使用。
          '';

          url = "https://fontdasu.com/179";
        }
      ];

      styles = [
        "art"
        "sans"
      ];

      vendor = "fontdasu";
    };
  };

  sourceRoot = ".";
}
