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

  pname = "apple-october-devanagari";
  version = "1.00";

  src1 = fetchurl {
    hash = "sha256-avteLO7v3qRzFpYo/pPpKop8yC1ch8GT3luI09w8oTY=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/54cbf8a9e85a5ceb07b47c401c380d0b9abaeee0.zip";
  };

  src2 = fetchurl {
    hash = "sha256-ygQXoCza4JLGinLZ0YQb9TyGK75QP1nnzvgQE6/1YDc=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/95e000691708017a7f93c3d893cfe2266694bb50.zip";
  };

  src3 = fetchurl {
    hash = "sha256-i+94xIDn+xMnGOgWhBSxhRXgv9Tl/QbnuBDfCsTvYDM=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/a88f6a2d8757eeb506537a96995a63b68a83cb34.zip";
  };

  meta = {
    description = "Apple October Devanagari font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed October Devanagari font family.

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
      AssetData/OctoberCompressedDevanagari.ttc \
      AssetData/OctoberCondensedDevanagari.ttc \
      AssetData/OctoberDevanagari.ttc

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "October Devanagari";

      languages = [
        "aa"
        "agr"
        "an"
        "anp"
        "ay"
        "ayc"
        "bem"
        "bh"
        "bhb"
        "bho"
        "bi"
        "br"
        "brx"
        "ch"
        "co"
        "da"
        "de"
        "doi"
        "en"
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
        "hi"
        "hif"
        "hne"
        "ho"
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "kj"
        "kok"
        "kwm"
        "lb"
        "li"
        "lij"
        "mag"
        "mai"
        "mfe"
        "mg"
        "mjw"
        "mr"
        "ms"
        "nb"
        "nds"
        "ne"
        "ng"
        "nl"
        "nn"
        "no"
        "nr"
        "nso"
        "oc"
        "om"
        "pap-an"
        "pap-aw"
        "pt"
        "raj"
        "rm"
        "rn"
        "rw"
        "sa"
        "sc"
        "sg"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "the"
        "tn"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
        "vot"
        "wa"
        "wae"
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
        "sans"
      ];

      vendor = "apple";
    };
  };
}
