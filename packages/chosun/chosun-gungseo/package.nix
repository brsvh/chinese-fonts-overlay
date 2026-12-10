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

  pname = "chosun-gungseo";
  version = "1.00";

  src = fetchurl {
    hash = "sha256-EbV2m37d8Mnst31hY22XKp6tZ++gRnTtVcpfZE08BXU=";
    url = "https://fontdown.chosun.com/100/ChosunGs.zip";
  };

  meta = {
    description = "Chosun Gungseo Korean calligraphic brush typeface";
    homepage = "https://event.chosun.com/100/100font.html";
    license = licenses.chosun-font-license;

    longDescription = ''
      Provides Chosun Gungseo, a Korean brush calligraphic typeface
      adapted for horizontal typesetting from Chosun Ilbo Co., Ltd.

      Intellectual property rights belong to Chosun Ilbo Co., Ltd..
      The Chosun Centennial and Chosun Ilbo font license permits free
      personal, corporate, and unmodified redistribution, but prohibits
      charging fees for copying or distribution, modifying the font
      files, or selling modified versions.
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

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/chosun \
      ChosunGs.TTF

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "조선궁서체";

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

      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            本字体知识产权归（株）朝鲜日报社（(주)조선일보사）所有，向个人及企业用户免费提供并允许自由原样再分发。

            任何情况下不得因复制或分发收取费用，不得修改字体文件或修改后销售，须按原始分发形态使用。
          '';

          url = "https://event.chosun.com/100/100font.html";
        }
      ];

      styles = [
        "cal"
        "kai"
      ];

      vendor = "chosun";
    };
  };
}
