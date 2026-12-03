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

  pname = "shippori-mincho-b1";
  rev = "63431fee6c2cfea772325d6251d2935b7cfa7c6d";
  version = "3.110";

  boldSrc = fetchurl {
    hash = "sha256-HZBXOriFn8tf7lSkhfXjWfPu1uFkdrj8C4bdghMLYAA=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMinchoB1-Bold.ttf";
  };

  extraBoldSrc = fetchurl {
    hash = "sha256-8XuembWux77KG+mlkU6lf1PBjYLDAQsdEVJrwG1WYBM=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMinchoB1-ExtraBold.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-QfugVieb5fRf+ameRLe1OJe0JzL1gG2OZm4KtJrGvTg=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/OFL.txt";
  };

  mediumSrc = fetchurl {
    hash = "sha256-EWjcBOv4wd9Qg22r8iae2xrNTxfMdI3TyYeuamXudHg=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMinchoB1-Medium.ttf";
  };

  meta = {
    description = "Shippori Mincho B1 ink-bleed old-style Japanese serif fonts from FONTDASU";

    homepage = [
      "https://fontdasu.com/shippori-mincho/"
      "https://github.com/fontdasu/ShipporiMincho"
    ];

    license = licenses.ofl;

    longDescription = ''
      Provides Shippori Mincho B1 from FONTDASU (Tadano Bonji), a variant of
      Shippori Mincho with softer, ink-bleed letterpress stroke corners for a
      warmer printed appearance. Includes Regular, Medium, SemiBold, Bold,
      and ExtraBold TrueType styles.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };

  regularSrc = fetchurl {
    hash = "sha256-j/fOcU39MlA1+SSvbRYyrNdTCZ3dvIaXIqwk9okk2UQ=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMinchoB1-Regular.ttf";
  };

  semiBoldSrc = fetchurl {
    hash = "sha256-D4p9/+N+S74YkIME99KLdud12CysAsedohpioHjIiQA=";
    url = "https://raw.githubusercontent.com/fontdasu/ShipporiMincho/${rev}/fonts/ttf/ShipporiMinchoB1-SemiBold.ttf";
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
    install -Dm444 ${boldSrc} "$fontDir/ShipporiMinchoB1-Bold.ttf"
    install -Dm444 ${extraBoldSrc} "$fontDir/ShipporiMinchoB1-ExtraBold.ttf"
    install -Dm444 ${mediumSrc} "$fontDir/ShipporiMinchoB1-Medium.ttf"
    install -Dm444 ${regularSrc} "$fontDir/ShipporiMinchoB1-Regular.ttf"
    install -Dm444 ${semiBoldSrc} "$fontDir/ShipporiMinchoB1-SemiBold.ttf"
    install -Dm444 ${licenseSrc} "$docDir/OFL.txt"

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "しっぽり明朝 B1";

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
