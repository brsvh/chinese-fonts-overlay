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

  pname = "tanuki-tanugo-round";
  version = "1.10";

  meta = {
    description = "Tanugo Round rounded Japanese sans-serif font family from Tanuki Font";

    homepage = [
      "https://tanukifont.com/tanugo/"
      "https://github.com/tanukifont/Tanugo"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Tanugo Round from Tanukizamurai (Tanuki Font), the rounded
      companion family to Tanugo derived from Yusei Magic with soft stroke
      terminals. Includes the Light, Regular, and Bold OpenType weights
      covering hiragana, katakana, Latin, and JIS level 1, level 2, and IBM
      extended kanji.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-Hd/x4aE9flWkZKHxeRMazEE0mOTDI1u2QVTLNJCkmEw=";
    url = "https://tanukifont.com/download/Tanugo_1_10.zip";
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

    fontDir=$out/share/fonts/opentype/tanuki
    docDir=$out/share/doc/${pname}
    install -Dm444 -t "$fontDir" \
      Tanugo-Round-Light.otf \
      Tanugo-Round-Regular.otf \
      Tanugo-Round-Bold.otf
    install -Dm444 -t "$docDir" readme_tanugo.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "たぬゴ丸";
      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bg"
        "bi"
        "br"
        "ch"
        "co"
        "cy"
        "da"
        "de"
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
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "is"
        "it"
        "ja"
        "kj"
        "kum"
        "kwm"
        "lb"
        "li"
        "lij"
        "mfe"
        "mg"
        "mhr"
        "mjw"
        "ms"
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
        "pt"
        "rm"
        "rn"
        "ru"
        "rw"
        "sc"
        "sel"
        "sg"
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
        "to"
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
      licenseCost = "free";

      styles = [
        "rounded"
        "sans"
      ];

      vendor = "tanuki";
    };
  };

  sourceRoot = ".";
}
