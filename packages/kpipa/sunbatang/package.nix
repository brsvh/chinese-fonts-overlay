{
  fetchurl,
  lib,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "sunbatang";
  version = "1.020";

  curlOptsList = [
    "--referer"
    "https://baro.kpipa.or.kr/font/"
    "--user-agent"
    "Mozilla/5.0 (X11; Linux x86_64; rv:128.0) Gecko/20100101 Firefox/128.0"
  ];

  lightSrc = fetchurl {
    inherit
      curlOptsList
      ;

    hash = "sha256-63FGVkbJsKjwIS7utCU2KGba/GDBfKlSMqVL8pr72x4=";
    url = "https://baro.kpipa.or.kr/font/static/down/SunBatang-Light.otf";
  };

  mediumSrc = fetchurl {
    inherit
      curlOptsList
      ;

    hash = "sha256-CZ72VyfCSUB0KDj7ct6uMR2UF65Bzw/iThFo/6rDIj0=";
    url = "https://baro.kpipa.or.kr/font/static/down/SunBatang-Medium.otf";
  };

  boldSrc = fetchurl {
    inherit
      curlOptsList
      ;

    hash = "sha256-L1VOTHbdizWOJ/IzHeIRTVRmpR4Hk3h1NJ99FwF9/Lo=";
    url = "https://baro.kpipa.or.kr/font/static/down/SunBatang-Bold.otf";
  };

  meta = {
    description = "SunBatang Korean book serif OpenType font family from KPIPA";
    homepage = "https://baro.kpipa.or.kr/font/";
    license = licenses.kpipa-sunbatang-license;

    longDescription = ''
      Provides SunBatang in Light, Medium, and Bold OpenType weights, a
      Korean body serif font family published by the Publication Industry
      Promotion Agency of Korea (KPIPA) and produced by YoonDesign.

      The KPIPA SunBatang license allows free personal and commercial use
      across print, publishing, web, video, e-books, devices, servers, and
      font embedding, but prohibits modifying, converting, adapting, or
      renaming the font files and prohibits unauthorized commercial sale or
      redistribution to third parties.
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
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/opentype/kpipa
    install -Dm444 ${lightSrc} "$fontDir/SunBatang-Light.otf"
    install -Dm444 ${mediumSrc} "$fontDir/SunBatang-Medium.otf"
    install -Dm444 ${boldSrc} "$fontDir/SunBatang-Bold.otf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "순바탕";
      embedding = true;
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
            本字体知识产权归韩国出版文化产业振兴院（KPIPA）所有，向个人及企业用户免费提供；以官网当前许可条款为准（不适用旧传 OFL 说法）。

            严禁修改、变形（含格式转换）、改作或改名，亦严禁未经许可擅自向第三方商业销售或再分发；官网许可表明确允许网站服务器、应用／设备搭载、电子书及字体文件嵌入服务，故本包将嵌入式使用覆写为允许。
          '';

          url = "https://baro.kpipa.or.kr/font/license/";
        }
      ];

      styles = [
        "serif"
        "song"
      ];

      vendor = "kpipa";
    };
  };
}
