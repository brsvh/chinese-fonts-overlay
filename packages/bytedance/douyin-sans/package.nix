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

  pname = "douyin-sans";
  version = "1.01";
  rev = "327565b61501d7a6d4902ed6ce417a7bd2ae54e6";

  fontSrc = fetchurl {
    hash = "sha256-++z6zfrDOYJ3TjAQc6jTV6CcaYzTE0u23ewPW/wmj6E=";
    url = "https://raw.githubusercontent.com/bytedance/fonts/${rev}/DouyinSans/DouyinSansBold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-ptVwCgAuoyvPvjMQJT1gOZdoPayKxjd343XQbAfDDqY=";
    url = "https://raw.githubusercontent.com/bytedance/fonts/${rev}/DouyinSans/OFL.txt";
  };

  meta = {
    description = "Douyin Sans Bold display TrueType font from ByteDance";
    homepage = "https://github.com/bytedance/fonts";
    license = licenses.ofl;

    longDescription = ''
      Provides Douyin Sans Bold, the official Simplified Chinese and Latin
      display sans-serif typeface released by the Douyin Brand Creative
      Center at ByteDance under the SIL Open Font License 1.1.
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
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm444 ${fontSrc} \
      $out/share/fonts/truetype/bytedance/DouyinSansBold.ttf
    install -Dm444 ${licenseSrc} \
      $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "抖音美好体";
      languages = [
        "agr"
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kum"
        "kwm"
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
        "zh-cn"
        "zh-sg"
        "zu"
      ];
      licenseCost = "free";

      styles = [
        "hei"
        "sans"
      ];

      vendor = "bytedance";
    };
  };
}
