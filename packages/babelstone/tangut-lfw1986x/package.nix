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

  pname = "babelstone-tangut-lfw1986x";
  version = "2.00";

  meta = {
    description = "BabelStone Tangut LFW1986X public-domain PUA Tangut index scan font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/TangutScan.html"
    ];

    license = licenses.publicDomain;

    longDescription = ''
      Provides BabelStone Tangut LFW1986X from BabelStone, a public-domain
      Private Use Area scan font covering 5,817 Tangut characters from the
      radical/stroke index of Li Fanwen's 1986 Study of the Homophones.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-+BjSPEkSl90LPsIrWWXzc+3IyORQKhOyPiQcC/ReEB8=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneTangutLFW1986X.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneTangutLFW1986X.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Tangut LFW1986X";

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
