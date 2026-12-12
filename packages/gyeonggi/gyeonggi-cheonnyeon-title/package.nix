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

  pname = "gyeonggi-cheonnyeon-title";
  version = "1.100";

  src = fetchurl {
    curlOptsList = [
      "--referer"
      "https://www.gg.go.kr/contents/contents.do?ciIdx=679&menuId=2457"
      "--user-agent"
      "Mozilla/5.0 (X11; Linux x86_64; rv:128.0) Gecko/20100101 Firefox/128.0"
    ];

    hash = "sha256-zEAT3KJibzgPa05ftwynxZ9BwEsQxFahIktMDKGV48M=";
    name = "gyeonggi-cheonnyeon-260917.zip";
    url = "https://www.gg.go.kr/uploads/CONTENTS/site/gg/%EA%B2%BD%EA%B8%B0%EC%B2%9C%EB%85%84%EC%B2%B4_260917.zip";
  };

  meta = {
    description = "Gyeonggi Cheonnyeon Title Korean display OpenType font family";
    homepage = "https://www.gg.go.kr/contents/contents.do?ciIdx=679&menuId=2457";
    license =
      licenses.gyeonggi-cheonnyeon-font-license;

    longDescription = ''
      Provides Gyeonggi Cheonnyeon Title (GyeonggiTitleOTF) in Light,
      Medium, and Bold weights together with its vertical-writing Bold
      variant (GyeonggiTitleVOTF) in OpenType format, published by Gyeonggi
      Province and developed with PYJ&TYPOLAB.

      The Gyeonggi Cheonnyeon font license permits free personal and
      commercial use across print, web, video, logos, signage, and bundling
      with software, while prohibiting paid sale or paid transfer of the
      font files themselves.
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

    fontDir=$out/share/fonts/opentype/gyeonggi
    install -Dm444 ./*/OTF/*OTF_Light.otf \
      "$fontDir/GyeonggiTitleOTF-Light.otf"
    install -Dm444 ./*/OTF/*OTF_Medium.otf \
      "$fontDir/GyeonggiTitleOTF-Medium.otf"
    boldFont=$(
      find . -path '*/OTF/*' \
        \( -name '*제목OTF_Bold.otf' -o -name '*#Uc81c#Ubaa9OTF_Bold.otf' \)
    )
    install -Dm444 "$boldFont" \
      "$fontDir/GyeonggiTitleOTF-Bold.otf"
    install -Dm444 ./*/OTF/*OTFV_Bold.otf \
      "$fontDir/GyeonggiTitleVOTF-Bold.otf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "경기천년제목";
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
            京畿道（경기도）官网声明本字体无需特别许可即可免费下载，可自由用于视频、印刷、网页、标识、招牌及随程序搭载分发；但禁止将字体文件本身原样销售或有偿转让。
          '';

          url = "https://www.gg.go.kr/contents/contents.do?ciIdx=679&menuId=2457";
        }
      ];

      styles = [
        "hei"
        "sans"
      ];

      vendor = "gyeonggi";
    };
  };
}
