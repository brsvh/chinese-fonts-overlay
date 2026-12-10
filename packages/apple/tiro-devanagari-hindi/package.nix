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

  pname = "apple-tiro-devanagari-hindi";
  version = "1.20";

  src = fetchurl {
    hash = "sha256-yjJDsPx7Lu2T6+7m0DIh2qGtRQ50iVad5f8tKX1P8BQ=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/5975943346029fea9d7d9159399e738f018710f3.zip";
  };

  meta = {
    description = "Apple Tiro Devanagari Hindi font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed Tiro Devanagari Hindi font family.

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
    src
    version
    ;

  nativeBuildInputs = [
    unzip
  ];

  unpackPhase = ''
    runHook preUnpack

    unzip -oq ${src} 'AssetData/*' -d .

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/opentype/apple \
      AssetData/TiroHindi.ttc

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Tiro Devanagari Hindi";

      languages = [
        "aa"
        "agr"
        "an"
        "anp"
        "ast"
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
        "ki"
        "kj"
        "kok"
        "kwm"
        "la"
        "lb"
        "li"
        "lij"
        "mag"
        "mai"
        "mfe"
        "mg"
        "mi"
        "miq"
        "mjw"
        "mr"
        "ms"
        "na"
        "nb"
        "nds"
        "ne"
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
        "serif"
      ];

      vendor = "apple";
    };
  };
}
