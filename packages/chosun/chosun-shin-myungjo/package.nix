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

  pname = "chosun-shin-myungjo";
  version = "1.00";

  src = fetchurl {
    hash = "sha256-Y8eFH1H+YRHUoaQZKIg/b07jVaXcw87UKaB7aOI5rKQ=";
    url = "https://fontdown.chosun.com/100/ChosunSm.zip";
  };

  meta = {
    description = "Chosun Shin Myungjo Korean serif typeface";
    homepage = "https://event.chosun.com/100/100font.html";
    license = licenses.chosun-font-license;

    longDescription = ''
      Provides Chosun Shin Myungjo, a refined Korean serif typeface
      for headlines and body copy from Chosun Ilbo Co., Ltd.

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
      ChosunSm.TTF

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "조선신명조";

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
        "serif"
        "song"
      ];

      vendor = "chosun";
    };
  };
}
