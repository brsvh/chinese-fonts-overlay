{
  _7zz,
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

  pname = "apple-sf-pro";
  version = "1.00";

  src = fetchurl {
    hash = "sha256-CtitFyghLPSBIGyYseX4r+bo2XPhTRw30SXW5Uma1u0=";
    url = "https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg";
  };

  meta = {
    description = "Apple SF Pro sans-serif font family";
    homepage = "https://developer.apple.com/fonts/";
    license = licenses.apple-fonts-license;

    longDescription = ''
      Provides Apple Developer SF Pro sans-serif font family.

      Obtain a valid license under the Apple Fonts License Agreement
      before use. Apple limits these fonts to creating user interface
      mock-ups for software products running on Apple platforms, and
      prohibits redistributing the font files or publishing them
      through a binary cache.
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
    _7zz
  ];

  unpackPhase = ''
    runHook preUnpack

    mkdir -p dmg pkg mid payload
    7zz x -y -odmg ${src} >/dev/null
    pkgFile=$(find dmg -name '*.pkg' | head -n 1)
    7zz x -y -opkg "$pkgFile" >/dev/null
    while IFS= read -r -d "" pl; do
      7zz x -y -omid "$pl" >/dev/null
    done < <(find pkg -type f \( -name 'Payload' -o -name 'Payload~' \) -print0)
    while IFS= read -r -d "" cf; do
      7zz x -y -opayload "$cf" >/dev/null
    done < <(find mid -type f -name 'Payload*' -print0)

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    find payload -type f \( -iname '*.otf' -o -iname '*.otc' \) \
      -exec install -Dm444 -t "$out/share/fonts/opentype/apple" {} +
    find payload -type f \( -iname '*.ttf' -o -iname '*.ttc' \) \
      -exec install -Dm444 -t "$out/share/fonts/truetype/apple" {} +

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "SF Pro";

      languages = [
        "aa"
        "ab"
        "agr"
        "an"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "ba"
        "be"
        "bem"
        "ber-dz"
        "bg"
        "bi"
        "bin"
        "br"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "chm"
        "co"
        "crh"
        "cs"
        "csb"
        "cv"
        "cy"
        "da"
        "de"
        "dsb"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fi"
        "fil"
        "fj"
        "fo"
        "fr"
        "fur"
        "fy"
        "ga"
        "gd"
        "gl"
        "gn"
        "gv"
        "ha"
        "haw"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "hz"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "kaa"
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "ku-tr"
        "kum"
        "kv"
        "kw"
        "kwm"
        "ky"
        "la"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mi"
        "miq"
        "mjw"
        "mk"
        "mn-mn"
        "mo"
        "ms"
        "mt"
        "na"
        "nb"
        "nds"
        "ng"
        "nhn"
        "niu"
        "nl"
        "nn"
        "no"
        "nr"
        "nso"
        "nv"
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "qu"
        "quz"
        "rif"
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sah"
        "sc"
        "se"
        "sel"
        "sg"
        "sgs"
        "sh"
        "shs"
        "sk"
        "sl"
        "sm"
        "sma"
        "smj"
        "smn"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "tg"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "tt"
        "ty"
        "tyv"
        "uk"
        "unm"
        "uz"
        "ve"
        "vi"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
        "xh"
        "yap"
        "yo"
        "yuw"
        "za"
        "zu"
      ];

      licenseCost = "paid";

      notices = [
        {
          level = "caution";

          text = ''
            Apple 开发者字体是专有软件，受 Apple Fonts License Agreement 约束。这个仓库只提供本地构建与安装表达式，不授予额外使用或再分发权利。

            相关限制可以概括为：仅限用于为 Apple 平台软件产品设计用户界面原型，不得用于非 Apple 平台或一般再分发。
          '';
        }
      ];

      styles = [
        "rounded"
        "sans"
      ];

      vendor = "apple";
    };
  };
}
