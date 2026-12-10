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

  pname = "apple-october-gujarati";
  version = "1.00";

  src1 = fetchurl {
    hash = "sha256-JbLp1j9h0jKkp3LmKbNpjEWq46z2j5H8Q0ijoLpVSc4=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/63e9e67088fd1e071d565ac8fdd05acce1937ab1.zip";
  };

  src2 = fetchurl {
    hash = "sha256-U1tDCkIWfA2NUh2JaEMPVtRi3WCkDIXIC1xRl15W9TY=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/81a486d7b3c6f7521196e4299dd73ec78e907103.zip";
  };

  src3 = fetchurl {
    hash = "sha256-Grw4kmG9ZcFCWtpmfNt29PHVBlcnp55Kq4gcO2uZr2o=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/8fde1e348253b061c28edc8cc0a44dbb9af54d84.zip";
  };

  meta = {
    description = "Apple October Gujarati font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed October Gujarati font family.

      Obtain a valid license under the Software License Agreement for
      macOS before use. Use these fonts only while running macOS on
      Apple-branded hardware, check per-font embedding restrictions
      before embedding, and do not redistribute the font files or
      publish them through a binary cache.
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

  nativeBuildInputs = [
    unzip
  ];

  srcs = [
    src1
    src2
    src3
  ];

  unpackPhase = ''
    runHook preUnpack

    unzip -oq ${src1} 'AssetData/*' -d .
    unzip -oq ${src2} 'AssetData/*' -d .
    unzip -oq ${src3} 'AssetData/*' -d .

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/opentype/apple \
      AssetData/OctoberCompressedGujarati.ttc \
      AssetData/OctoberCondensedGujarati.ttc \
      AssetData/OctoberGujarati.ttc

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "October Gujarati";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "be"
        "bem"
        "bg"
        "bi"
        "bin"
        "br"
        "bs"
        "ca"
        "ce"
        "ch"
        "co"
        "crh"
        "cs"
        "csb"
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
        "gu"
        "gv"
        "haw"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "ki"
        "kj"
        "kl"
        "ku-tr"
        "kum"
        "kw"
        "kwm"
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
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sc"
        "sco"
        "se"
        "sel"
        "sg"
        "sgs"
        "sk"
        "sl"
        "sm"
        "sma"
        "smj"
        "smn"
        "sms"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "ty"
        "uk"
        "unm"
        "uz"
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
            Apple 字体是专有软件，受 Software License Agreement for macOS 约束。这个仓库只提供本地构建与安装表达式，不授予额外使用或再分发权利。

            相关限制可以概括为：您只能在运行 macOS 的 Apple 品牌计算机上使用它们，且文档嵌入须遵循各字体文件附带的嵌入限制。
          '';
        }
      ];

      styles = [
        "sans"
      ];

      vendor = "apple";
    };
  };
}
