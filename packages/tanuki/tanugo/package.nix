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

  pname = "tanuki-tanugo";
  version = "1.10";

  meta = {
    description = "Tanugo angular Japanese display sans-serif font family from Tanuki Font";

    homepage = [
      "https://tanukifont.com/tanugo/"
      "https://github.com/tanukifont/Tanugo"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Tanugo (angular style) from Tanukizamurai (Tanuki Font), an
      open-source Japanese font family derived from Yusei Magic with friendly
      pen-inspired proportions suited for headings and body text. Includes
      the ExtraLight, Light, Regular, and Bold OpenType weights covering
      hiragana, katakana, Latin, and JIS level 1, level 2, and IBM extended
      kanji.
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
      Tanugo-ExtraLight.otf \
      Tanugo-Light.otf \
      Tanugo-Regular.otf \
      Tanugo-Bold.otf
    install -Dm444 -t "$docDir" readme_tanugo.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "たぬゴ";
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
        "hei"
        "sans"
      ];

      vendor = "tanuki";
    };
  };

  sourceRoot = ".";
}
