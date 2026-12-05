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

  pname = "tanuki-oshidashi-m-gothic";
  version = "0.600.1";

  meta = {
    description = "Oshidashi M Gothic vertical-contrast Japanese sans font from Tanuki Font";
    homepage = "https://tanukifont.com/oshidashi-m-gothic/";
    license = licenses.mplus;

    longDescription = ''
      Provides Oshidashi M Gothic from Tanukizamurai (Tanuki Font), a
      Japanese sans-serif derivative of legacy M+ 1c Thin with thickened
      vertical strokes that add subtle Mincho-like contrast. Covers JIS
      level 1 kanji, partial JIS level 2 kanji, kana, and Latin under the
      legacy M+ Font License.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-xUF2xgV8Q7kpHAfw8KgHq+y6S4iduvxBJFNPkMhp1GI=";
    url = "https://tanukifont.com/download/Oshidashi-M-Gothic_0_600_1.zip";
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
    install -Dm444 -t "$fontDir" Oshidashi-M-Gothic.otf
    install -Dm444 -t "$docDir" readme.txt

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "押出Mゴシック";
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
        "ki"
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
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tn"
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
