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

  pname = "apple-arial-unicode-ms";
  version = "1.00";

  src = fetchurl {
    hash = "sha256-NXVZhPUUqi3msWRHCSPhdEdImuRlrLDQk2nPlf57H6I=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/c182cbd3e0299f2eff7a942c0e97badf2d33d9be.zip";
  };

  meta = {
    description = "Apple Arial Unicode MS font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed Arial Unicode MS font family.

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

    install -Dm444 -t $out/share/fonts/truetype/apple \
      AssetData/ARIALUNI.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Arial Unicode MS";

      languages = [
        "aa"
        "ab"
        "af"
        "agr"
        "ak"
        "an"
        "anp"
        "ar"
        "as"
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
        "bh"
        "bhb"
        "bho"
        "bi"
        "bin"
        "bm"
        "bn"
        "br"
        "brx"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "chm"
        "ckb"
        "cmn"
        "co"
        "crh"
        "cs"
        "csb"
        "cv"
        "cy"
        "da"
        "de"
        "doi"
        "dsb"
        "ee"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fat"
        "ff"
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
        "ha"
        "hak"
        "haw"
        "he"
        "hi"
        "hif"
        "hne"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "hy"
        "hz"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "ja"
        "ka"
        "kaa"
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "kn"
        "ko"
        "kok"
        "ku-iq"
        "ku-ir"
        "ku-tr"
        "kum"
        "kv"
        "kwm"
        "ky"
        "la"
        "lah"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "ln"
        "lo"
        "lt"
        "lv"
        "lzh"
        "mag"
        "mai"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mi"
        "miq"
        "mjw"
        "ml"
        "mn-mn"
        "mr"
        "ms"
        "mt"
        "na"
        "nan"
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
        "nv"
        "ny"
        "oc"
        "om"
        "or"
        "os"
        "ota"
        "pa"
        "pa-pk"
        "pap-an"
        "pap-aw"
        "pl"
        "ps-af"
        "ps-pk"
        "pt"
        "qu"
        "quz"
        "raj"
        "rif"
        "rm"
        "rn"
        "ru"
        "rw"
        "sa"
        "sah"
        "sc"
        "sd"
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
        "sms"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "ta"
        "tcy"
        "te"
        "tg"
        "th"
        "the"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "tt"
        "tw"
        "ty"
        "tyv"
        "ug"
        "uk"
        "unm"
        "ur"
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
        "yi"
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zh-tw"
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
