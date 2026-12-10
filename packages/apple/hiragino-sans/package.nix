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

  pname = "apple-hiragino-sans";
  version = "8.31";

  src1 = fetchurl {
    hash = "sha256-LqaxfNbu7JuTIK5GtLX3tmf+OybrlH/FPvp4WOE2BOY=";
    url = "https://updates.cdn-apple.com/2022/mobileassets/071-94074/A35B26C1-991C-4C22-B709-5C253473EE88/com_apple_MobileAsset_Font7/81f67094cb103fcc56d07709e2fd4a672cdf56aa.zip";
  };

  src2 = fetchurl {
    hash = "sha256-gxwk0Ky1u3N4RK/arfAy/FgP+XL45jAgjaUbLzN7NLw=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/0a753f8fb80bca01a195ddf5fee2683b754cec6c.zip";
  };

  src3 = fetchurl {
    hash = "sha256-Yx317OaghQ6pZjz2GbC9Ec5YsAegifDhBGoqKLepiyw=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/124f48b467afd74626cf1a3c809cc2c257ecf983.zip";
  };

  src4 = fetchurl {
    hash = "sha256-4ZzbRPVumLKQSffKmrUQiw/g1ThN8RlEm145tzukte4=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/7766265bc14cfbff32d36c098e5fff5d0db8bcad.zip";
  };

  src5 = fetchurl {
    hash = "sha256-yEFibqpgaBsphkVihNSslzQK8exVPQ3b8+7esNgl0hA=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/a8b2dd673e5c00e94a36ea74aea271aaeebc03d2.zip";
  };

  src6 = fetchurl {
    hash = "sha256-asL4wtJTpDeTxLJ3PQJw6gIbjCmHFSGJc2CjrYxsa/c=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/b21cb4403e9fdf1d69d0c9b940e461214e869362.zip";
  };

  meta = {
    description = "Apple Hiragino Sans Japanese sans-serif font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed Hiragino Sans Japanese sans-serif font family.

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
    src4
    src5
    src6
  ];

  unpackPhase = ''
    runHook preUnpack

    unzip -oq ${src1} 'AssetData/*' -d .
    unzip -oq ${src2} 'AssetData/*' -d .
    unzip -oq ${src3} 'AssetData/*' -d .
    unzip -oq ${src4} 'AssetData/*' -d .
    unzip -oq ${src5} 'AssetData/*' -d .
    unzip -oq ${src6} 'AssetData/*' -d .

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/opentype/apple \
      AssetData/HiraginoSans-W0.ttc \
      AssetData/HiraginoSans-W1.ttc \
      AssetData/HiraginoSans-W2.ttc \
      AssetData/HiraginoSans-W4.ttc \
      AssetData/HiraginoSans-W8.ttc \
      AssetData/HiraginoSans-W9.ttc

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "ヒラギノ角ゴシック";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ch"
        "co"
        "cs"
        "csb"
        "da"
        "de"
        "dsb"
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
        "gd"
        "gl"
        "gv"
        "haw"
        "ho"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "ja"
        "ki"
        "kj"
        "ku-tr"
        "kum"
        "kwm"
        "lb"
        "li"
        "lij"
        "mfe"
        "mg"
        "mhr"
        "miq"
        "mjw"
        "ms"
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
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "qu"
        "quz"
        "rm"
        "rn"
        "ru"
        "rw"
        "sc"
        "sel"
        "sg"
        "sk"
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tk"
        "tn"
        "to"
        "tpi"
        "ts"
        "ty"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "xh"
        "yap"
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
        "hei"
        "sans"
      ];

      vendor = "apple";
    };
  };
}
