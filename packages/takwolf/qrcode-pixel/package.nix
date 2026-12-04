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

  pname = "qrcode-pixel";
  version = "1.9.0";

  meta = {
    description = "QRCode Pixel font rendering characters as QR codes from TakWolf";

    homepage = [
      "https://qrcode-pixel-font.takwolf.com/"
      "https://github.com/TakWolf/qrcode-pixel-font"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides QRCode Pixel Regular from TakWolf, a novelty OpenType CFF
      pixel symbol font that renders each supported Unicode character as a
      scannable square QR code glyph.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-ybbvqzSvg8X4pBxAQjgFX9hu3dIwy/g8BqAmUWK10Zc=";
    url = "https://github.com/TakWolf/qrcode-pixel-font/releases/download/${version}/qrcode-pixel-font-otf-v${version}.zip";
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

    install -Dm444 qrcode-pixel.otf "$fontDir/qrcode-pixel.otf"
    install -Dm444 OFL.txt "$docDir/OFL.txt"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "二维码像素字体";

      languages = [
        "aa"
        "ab"
        "af"
        "agr"
        "ak"
        "am"
        "an"
        "anp"
        "ar"
        "as"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "az-ir"
        "ba"
        "ban"
        "bax"
        "be"
        "bem"
        "ber-dz"
        "ber-ma"
        "bg"
        "bh"
        "bhb"
        "bho"
        "bi"
        "bin"
        "bku"
        "blt"
        "bm"
        "bn"
        "bo"
        "br"
        "brx"
        "bs"
        "bua"
        "byn"
        "ca"
        "ce"
        "ch"
        "chm"
        "chr"
        "cjm"
        "ckb"
        "cmn"
        "co"
        "cop"
        "crh"
        "cs"
        "csb"
        "cu"
        "cv"
        "cy"
        "da"
        "de"
        "doi"
        "dsb"
        "dv"
        "dz"
        "ee"
        "eky"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fa"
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
        "gez"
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
        "hnn"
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
        "ii"
        "ik"
        "io"
        "is"
        "it"
        "iu"
        "ja"
        "jv"
        "ka"
        "kaa"
        "kab"
        "khb"
        "ki"
        "kj"
        "kk"
        "kl"
        "km"
        "kn"
        "ko"
        "kok"
        "kr"
        "ks"
        "ku-am"
        "ku-iq"
        "ku-ir"
        "ku-tr"
        "kum"
        "kv"
        "kw"
        "kwm"
        "ky"
        "la"
        "lah"
        "lb"
        "lep"
        "lez"
        "lg"
        "li"
        "lif"
        "lij"
        "lis"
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
        "mid"
        "miq"
        "mjw"
        "mk"
        "ml"
        "mn-cn"
        "mn-mn"
        "mni"
        "mnw"
        "mo"
        "mr"
        "ms"
        "mt"
        "my"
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
        "nqo"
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
        "ro"
        "ru"
        "rw"
        "sa"
        "sah"
        "sam"
        "sat"
        "sc"
        "sco"
        "sd"
        "se"
        "sel"
        "sg"
        "sgs"
        "sh"
        "shn"
        "shs"
        "si"
        "sid"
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
        "su"
        "sv"
        "sw"
        "syr"
        "szl"
        "ta"
        "tbw"
        "tcy"
        "tdd"
        "te"
        "tg"
        "th"
        "the"
        "ti-er"
        "ti-et"
        "tig"
        "tk"
        "tl"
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
        "vai"
        "ve"
        "vi"
        "vo"
        "vot"
        "wa"
        "wae"
        "wal"
        "wen"
        "wo"
        "xh"
        "yap"
        "yi"
        "yo"
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zh-tw"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "art"
        "symbol"
      ];

      vendor = "takwolf";
    };
  };

  sourceRoot = ".";
}
