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

  pname = "fusion-pixel-12px-monospaced";
  version = "2026.11.10";

  meta = {
    description = "Fusion Pixel 12px monospaced pan-CJK and pan-Latin pixel OpenType font from TakWolf";

    homepage = [
      "https://fusion-pixel-font.takwolf.com/"
      "https://github.com/TakWolf/fusion-pixel-font"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Fusion Pixel Font 12px in monospaced OpenType CFF format from
      TakWolf, extending Ark Pixel Font with compatible open-source bitmap
      glyphs into a gothic pixel typeface with fixed half-width and
      full-width character cells. Includes the latin, zh-Hans, zh-Hant,
      zh-HK, zh-TW, ja, and ko regional glyph variants.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-kqp5WIefubvw+FGBhKlkG4PdlUM5e99dHFPLbNdcERo=";
    url = "https://github.com/TakWolf/fusion-pixel-font/releases/download/${version}/fusion-pixel-font-12px-monospaced-otf-v${version}.zip";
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

    fontDir=$out/share/fonts/opentype/takwolf
    docDir=$out/share/doc/${pname}

    install -Dm444 -t "$fontDir" fusion-pixel-12px-monospaced-*.otf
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
      displayName = "缝合像素字体 12px 等宽";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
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
        "gd"
        "gl"
        "gv"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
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

      styles = [
        "art"
        "hei"
        "mono"
        "sans"
      ];

      vendor = "takwolf";
    };
  };

  sourceRoot = ".";
}
