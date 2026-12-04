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

  pname = "fusion-poke-pixel-narrow";
  version = "2026.11.10";

  meta = {
    description = "Fusion Poke Pixel Narrow TrueType pixel font for mkxp-z from TakWolf";

    homepage = [
      "https://github.com/pixel-font-studio/fusion-poke-pixel-font"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Fusion Poke Pixel Narrow in TrueType format from TakWolf and
      Pixel Font Studio, a 13px condensed proportional pan-CJK and pan-Latin
      pixel typeface derived from Fusion Pixel Font as a Power Green Narrow
      replacement for the mkxp-z runtime, including latin, zh-Hans, zh-Hant,
      zh-HK, zh-TW, ja, and ko regional glyph variants.

      Its metrics include special compensation for mkxp-z font scaling and
      may not render properly in ordinary desktop applications.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-ecStv8e+88lEFLCy4TDmSPvcN77b1cLuxic5ZzCa5SM=";
    url = "https://github.com/pixel-font-studio/fusion-poke-pixel-font/releases/download/${version}/fusion-poke-pixel-font-v${version}.zip";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/takwolf
    docDir=$out/share/doc/${pname}

    install -Dm444 -t "$fontDir" fusion-poke-pixel-narrow-*.ttf
    install -Dm444 OFL.txt "$docDir/OFL.txt"
    while IFS= read -r licenseFile; do
      install -Dm444 "$licenseFile" "$docDir/$licenseFile"
    done < <(find LICENSES -type f | sort)

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "融合口袋像素字体 Narrow";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ast"
        "av"
        "ay"
        "ayc"
        "be"
        "bem"
        "bg"
        "bi"
        "br"
        "bs"
        "bua"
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
        "gv"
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
        "ja"
        "ki"
        "kj"
        "kl"
        "ko"
        "ku-tr"
        "kum"
        "kv"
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
        "se"
        "sel"
        "sg"
        "sk"
        "sl"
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
        "tk"
        "tn"
        "tpi"
        "tr"
        "ts"
        "uk"
        "unm"
        "uz"
        "ve"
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

      licenseCost = "free";

      notices = [
        {
          level = "warning";

          text = ''
            本字体为适配 mkxp-z 游戏运行时的字体缩放行为对度量参数做了特殊反向补偿，在普通桌面或排版应用中可能无法正常显示。
          '';

          url = "https://github.com/pixel-font-studio/fusion-poke-pixel-font";
        }
      ];

      styles = [
        "art"
        "hei"
        "sans"
      ];

      vendor = "takwolf";
    };
  };

  sourceRoot = ".";
}
