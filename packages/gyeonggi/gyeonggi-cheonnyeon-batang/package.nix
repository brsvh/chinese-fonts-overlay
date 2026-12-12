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

  pname = "gyeonggi-cheonnyeon-batang";
  version = "1.200";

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
    description = "Gyeonggi Cheonnyeon Batang Korean serif OpenType font family";
    homepage = "https://www.gg.go.kr/contents/contents.do?ciIdx=679&menuId=2457";
    license =
      licenses.gyeonggi-cheonnyeon-font-license;

    longDescription = ''
      Provides Gyeonggi Cheonnyeon Batang (GyeonggiBatangOTF) in Regular and
      Bold OpenType weights, the official body serif typeface published by
      Gyeonggi Province and developed with PYJ&TYPOLAB.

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
    install -Dm444 ./*/OTF/*OTF_Regular.otf \
      "$fontDir/GyeonggiBatangOTF-Regular.otf"
    boldFont=$(
      find . -path '*/OTF/*' \
        \( -name '*바탕OTF_Bold.otf' -o -name '*#Ubc14#Ud0d5OTF_Bold.otf' \)
    )
    install -Dm444 "$boldFont" \
      "$fontDir/GyeonggiBatangOTF-Bold.otf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "경기천년바탕";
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
        "serif"
        "song"
      ];

      vendor = "gyeonggi";
    };
  };
}
