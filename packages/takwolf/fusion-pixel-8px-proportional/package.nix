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

  pname = "fusion-pixel-8px-proportional";
  version = "2026.11.10";

  meta = {
    description = "Fusion Pixel 8px proportional pan-CJK and pan-Latin pixel OpenType font from TakWolf";

    homepage = [
      "https://fusion-pixel-font.takwolf.com/"
      "https://github.com/TakWolf/fusion-pixel-font"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Fusion Pixel Font 8px in proportional OpenType CFF format from
      TakWolf, combining compatible open-source bitmap glyphs into a gothic
      pixel typeface with natural character advances and kerning. Includes
      the latin, zh-Hans, zh-Hant, zh-HK, zh-TW, ja, and ko regional glyph
      variants.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-BItiR5uK9jPLufwC5ePTR/CsB/KsopOsnl5XNsPR8cI=";
    url = "https://github.com/TakWolf/fusion-pixel-font/releases/download/${version}/fusion-pixel-font-8px-proportional-otf-v${version}.zip";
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

    install -Dm444 -t "$fontDir" fusion-pixel-8px-proportional-*.otf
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
      displayName = "缝合像素字体 8px 比例";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "br"
        "bs"
        "ca"
        "ch"
        "co"
        "crh"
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
        "ho"
        "hr"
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
        "kl"
        "ko"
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
        "mfe"
        "mg"
        "mh"
        "mjw"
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
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "rm"
        "rn"
        "ro"
        "rw"
        "sc"
        "se"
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
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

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
