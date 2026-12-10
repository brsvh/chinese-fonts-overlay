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

  pname = "apple-yuppy-sc";
  version = "1.30";

  src = fetchurl {
    hash = "sha256-WnDNSO7pqPgzC8+1ND6d3WLRkGG/SwtoanZgDJRMIdA=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/0043f63e7a77429466937ff1ed80c2974b016e03.zip";
  };

  meta = {
    description = "Apple Yuppy SC Simplified Chinese casual display font";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed Yuppy SC Simplified Chinese casual display font.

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
      AssetData/YuppySC-Regular.otf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "雅痞-简";

      languages = [
        "agr"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bs"
        "ch"
        "cmn"
        "de"
        "eo"
        "et"
        "eu"
        "fi"
        "fj"
        "gv"
        "hak"
        "ho"
        "hr"
        "ia"
        "io"
        "ki"
        "kj"
        "kum"
        "kwm"
        "lg"
        "lt"
        "lzh"
        "mhr"
        "ms"
        "na"
        "nds"
        "ng"
        "nr"
        "ny"
        "om"
        "os"
        "pap-aw"
        "rn"
        "ru"
        "rw"
        "sel"
        "sgs"
        "sl"
        "sm"
        "sma"
        "sn"
        "sq"
        "ss"
        "st"
        "sw"
        "tk"
        "to"
        "ts"
        "uz"
        "vo"
        "vot"
        "wae"
        "xh"
        "yap"
        "za"
        "zh-cn"
        "zh-sg"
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
        "art"
        "handwritten"
      ];

      vendor = "apple";
    };
  };
}
