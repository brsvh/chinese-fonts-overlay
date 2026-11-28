{
  fetchurl,
  lib,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "babelstone-tangut-lfw1997";
  version = "2.00";

  meta = {
    description = "BabelStone Tangut LFW1997 public-domain PUA Tangut scan font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/TangutScan.html"
    ];

    license = licenses.publicDomain;

    longDescription = ''
      Provides BabelStone Tangut LFW1997 from BabelStone, a public-domain
      Private Use Area scan font covering 6,001 Tangut characters from Li
      Fanwen's 1997 Tangut-Chinese Dictionary.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-0oTq0wdGvUPCW/zCkVI/mG5J9/kBWVjKO4VI4XR6gtk=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneTangutLFW1997.ttf";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    src
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/babelstone
    install -Dm444 $src "$fontDir/BabelStoneTangutLFW1997.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Tangut LFW1997";

      languages = [
        "aa"
        "agr"
        "an"
        "ay"
        "ayc"
        "bem"
        "bi"
        "br"
        "ch"
        "da"
        "de"
        "en"
        "es"
        "eu"
        "fil"
        "fj"
        "fo"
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
        "kj"
        "kwm"
        "lb"
        "li"
        "lij"
        "mg"
        "mjw"
        "ms"
        "nb"
        "nds"
        "ng"
        "nl"
        "nn"
        "no"
        "nr"
        "oc"
        "om"
        "pap-an"
        "pap-aw"
        "pt"
        "rm"
        "rn"
        "rw"
        "sc"
        "sg"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "tpi"
        "ts"
        "unm"
        "uz"
        "vo"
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
        "serif"
        "song"
      ];

      vendor = "babelstone";
    };
  };
}
