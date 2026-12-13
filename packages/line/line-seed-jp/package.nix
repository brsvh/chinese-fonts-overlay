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

  pname = "line-seed-jp";
  version = "2024-11-05";

  src = fetchurl {
    hash = "sha256-dcAUTLEHbqH+XJvwgTljM9QLbUtmxfgSYE6sLAh/T0g=";
    url = "https://seed.line.me/src/images/fonts/LINE_Seed_JP.zip";
  };

  meta = {
    description = "LINE Seed JP Japanese OpenType font family";
    homepage = "https://seed.line.me/index_jp.html";
    license = licenses.ofl;

    longDescription = ''
      Provides LINE Seed JP Desktop OpenType fonts in Thin, Regular, Bold,
      and ExtraBold weights, the Japanese corporate sans-serif typeface
      family released by LY Corporation (LINE) under the SIL Open Font
      License 1.1.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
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

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/opentype/line \
      LINESeedJP_20241105/Desktop/OTF/LINESeedJP_OTF_*.otf
    install -Dm444 LINESeedJP_20241105/OFL.txt \
      $out/share/doc/${pname}/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "LINE Seed JP";
      languages = [
        "aa"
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
        "kj"
        "ku-tr"
        "kum"
        "kwm"
        "lb"
        "lez"
        "li"
        "lij"
        "lt"
        "mfe"
        "mg"
        "mhr"
        "mjw"
        "mo"
        "ms"
        "mt"
        "nb"
        "nds"
        "ng"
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
        "sel"
        "sg"
        "sk"
        "sl"
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "tk"
        "tn"
        "to"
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
        "xh"
        "yap"
        "yuw"
        "za"
        "zu"
      ];
      licenseCost = "free";

      styles = [
        "hei"
        "sans"
      ];

      vendor = "line";
    };
  };
}
