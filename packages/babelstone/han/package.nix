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

  pname = "babelstone-han";
  version = "16.0.3";

  meta = {
    description = "BabelStone Han comprehensive Unicode Song/Ming CJK serif font";

    homepage = [
      "https://www.babelstone.co.uk/Fonts/Han.html"
    ];

    license = licenses.arphicpl;

    longDescription = ''
      Provides BabelStone Han from Andrew West (BabelStone), a Song/Ming-style
      Unicode CJK serif font derived from AR PL Mingti2L Big5 and AR PL SungtiL
      GB under the original 1999 Arphic Public License. Covers over 60,000 Han
      ideographs across Unicode 16.0 CJK blocks and extensions.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  src = fetchurl {
    hash = "sha256-apKOQ27lLRhXwyteTV5x9PCp0TzPZg/E8f8I35MOEtw=";
    url = "https://www.babelstone.co.uk/Fonts/Download/BabelStoneHan-${version}.zip";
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

    fontDir=$out/share/fonts/truetype/babelstone
    install -Dm444 BabelStoneHan.ttf "$fontDir/BabelStoneHan.ttf"

    runHook postInstall
  '';

  nativeBuildInputs = [
    unzip
  ];

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "BabelStone Han";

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
        "cmn"
        "da"
        "es"
        "eu"
        "fil"
        "fj"
        "fur"
        "gl"
        "hak"
        "haw"
        "ho"
        "ht"
        "ia"
        "id"
        "ie"
        "io"
        "it"
        "ja"
        "kj"
        "kwm"
        "li"
        "lzh"
        "mg"
        "ms"
        "nb"
        "ng"
        "nhn"
        "nl"
        "nn"
        "no"
        "nr"
        "om"
        "pap-an"
        "pap-aw"
        "rm"
        "rn"
        "rw"
        "sc"
        "sg"
        "sm"
        "sma"
        "smj"
        "sn"
        "ss"
        "st"
        "sv"
        "sw"
        "to"
        "ts"
        "ty"
        "uz"
        "vo"
        "xh"
        "yap"
        "za"
        "zh-cn"
        "zh-sg"
        "zh-tw"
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

  sourceRoot = ".";
}
