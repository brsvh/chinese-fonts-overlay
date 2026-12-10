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

  pname = "apple-baloo-2";
  version = "1.64";

  src = fetchurl {
    hash = "sha256-8EgW3LzRiHqfDxtQvkGtN16SXMF0YTGc2qnexh+EA8w=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/e64d5aef4dc8d2e9371d07482b95320a1a398475.zip";
  };

  meta = {
    description = "Apple Baloo 2 font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed Baloo 2 font family.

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
      AssetData/Baloo-Devanagari.ttc

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Baloo 2";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "anp"
        "ast"
        "ay"
        "ayc"
        "az-az"
        "bem"
        "bh"
        "bhb"
        "bho"
        "bi"
        "bin"
        "br"
        "brx"
        "bs"
        "ca"
        "ch"
        "co"
        "crh"
        "cs"
        "csb"
        "cy"
        "da"
        "de"
        "doi"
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
        "gn"
        "gv"
        "haw"
        "hi"
        "hif"
        "hne"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ig"
        "io"
        "is"
        "it"
        "ki"
        "kj"
        "kl"
        "kok"
        "ku-tr"
        "kw"
        "kwm"
        "la"
        "lb"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mag"
        "mai"
        "mfe"
        "mg"
        "mh"
        "miq"
        "mjw"
        "mr"
        "ms"
        "mt"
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
        "nv"
        "ny"
        "oc"
        "om"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "qu"
        "quz"
        "raj"
        "rm"
        "rn"
        "ro"
        "rw"
        "sa"
        "sc"
        "se"
        "sg"
        "sgs"
        "sk"
        "sl"
        "sm"
        "sma"
        "smj"
        "smn"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "the"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "ty"
        "unm"
        "uz"
        "vi"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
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
        "art"
        "rounded"
      ];

      vendor = "apple";
    };
  };
}
