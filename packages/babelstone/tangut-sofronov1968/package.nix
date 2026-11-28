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

  pname = "babelstone-tangut-sofronov1968";
  version = "1.00";

  meta = {
    description = "BabelStone Tangut Sofronov1968 public-domain PUA Tangut scan font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/TangutScan.html"
    ];

    license = licenses.publicDomain;

    longDescription = ''
      Provides BabelStone Tangut Sofronov1968 from BabelStone, a public-domain
      Private Use Area scan font covering 5,819 Tangut characters from M. V.
      Sofronov's 1968 Grammar of the Tangut Language.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-UiGRn4x9BV6TLzkqfBEDsmitL5wpPdn3MYktqBdxTqw=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneTangutSofronov1968.ttf";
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
    install -Dm444 $src "$fontDir/BabelStoneTangutSofronov1968.ttf"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Tangut Sofronov1968";

      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "handwritten"
      ];

      vendor = "babelstone";
    };
  };
}
