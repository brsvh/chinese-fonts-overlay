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

  pname = "chosun-centennial";
  version = "1.02";

  src = fetchurl {
    hash = "sha256-bE58oQamydgfl7h36XmxRuthM5S8DqdDEUOypf0vTIU=";
    url = "https://fontdown.chosun.com/100/ChosunCentennial_otf2.zip";
  };

  meta = {
    description = "Chosun Centennial commemorative Korean display typeface";
    homepage = "https://event.chosun.com/100/100font.html";
    license = licenses.chosun-font-license;

    longDescription = ''
      Provides Chosun Centennial (OTF), a commemorative Korean display
      typeface developed by the Bang Il Young Cultural Foundation to
      revive 1920s Chosun Ilbo newspaper lettering.

      Intellectual property rights belong to Bang Il Young Cultural Foundation.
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

    install -Dm444 -t $out/share/fonts/opentype/chosun \
      ChosunCentennial_otf.otf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "조선100년체";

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
            本字体知识产权归方一荣文化财团（방일영문화재단）所有，向个人及企业用户免费提供并允许自由原样再分发。

            任何情况下不得因复制或分发收取费用，不得修改字体文件或修改后销售，须按原始分发形态使用。
          '';

          url = "https://event.chosun.com/100/100font.html";
        }
      ];

      styles = [
        "art"
        "serif"
      ];

      vendor = "chosun";
    };
  };
}
