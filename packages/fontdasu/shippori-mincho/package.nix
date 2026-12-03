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

  pname = "shippori-mincho";
  rev = "63431fee6c2cfea772325d6251d2935b7cfa7c6d";
  version = "3.110";

  boldSrc = fetchurl {
    hash = "sha256-voXu7Rl/VzqNjcsmY0eHF5V08/8Xmv7wd+z7jYHaog8=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMincho-Bold.ttf";
  };

  extraBoldSrc = fetchurl {
    hash = "sha256-Qs+5TdcfPfKvuDiFqoWUfV3QVvrTUbt/9DmJ+BEIazE=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMincho-ExtraBold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-QfugVieb5fRf+ameRLe1OJe0JzL1gG2OZm4KtJrGvTg=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/OFL.txt";
  };

  mediumSrc = fetchurl {
    hash = "sha256-i1NgW+IoeMBFA72TN81y5dTaGGzJqnsmpmbnAuIc+Ak=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMincho-Medium.ttf";
  };

  meta = {
    description = "Shippori Mincho old-style Japanese serif fonts from FONTDASU";

    homepage = [
      "https://fontdasu.com/shippori-mincho/"
      "https://github.com/fontdasu/ShipporiMincho"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Shippori Mincho from FONTDASU (Tadano Bonji), an old-style
      Japanese Mincho serif family inspired by Tokyo Tsukiji Type Foundry
      No. 5 movable type and pairing custom kana with kanji derived from
      GenRyu Mincho. Includes Regular, Medium, SemiBold, Bold, and ExtraBold
      TrueType styles.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  regularSrc = fetchurl {
    hash = "sha256-dD+VqSM4fZxdBwmwjpit9wb4cb+nzKoh699VJroIBHY=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMincho-Regular.ttf";
  };

  semiBoldSrc = fetchurl {
    hash = "sha256-5FZ1hxf3ElB0GeNbp2bB/bnEugc9rvbCxGlya+4isF0=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMincho-SemiBold.ttf";
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    version
    ;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/fontdasu
    docDir=$out/share/doc/${pname}
    install -Dm444 ${boldSrc} "$fontDir/ShipporiMincho-Bold.ttf"
    install -Dm444 ${extraBoldSrc} "$fontDir/ShipporiMincho-ExtraBold.ttf"
    install -Dm444 ${mediumSrc} "$fontDir/ShipporiMincho-Medium.ttf"
    install -Dm444 ${regularSrc} "$fontDir/ShipporiMincho-Regular.ttf"
    install -Dm444 ${semiBoldSrc} "$fontDir/ShipporiMincho-SemiBold.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "しっぽり明朝";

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
        "ja"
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
        "sm"
        "sma"
        "smj"
        "sn"
        "sq"
        "ss"
        "st"
        "sv"
        "sw"
        "to"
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

      vendor = "fontdasu";
    };
  };
}
