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

  pname = "ayaka14732-fanwun-ming";
  version = "2.100";

  src = fetchurl {
    hash = "sha256-cQE9Kksm06/UHUpyEQAvA6bBKi7RNcgWXsY58+5Yg3Y=";
    url = "https://github.com/ayaka14732/FanWunMing/releases/download/v${version}/FanWunMing.zip";
  };

  meta = {
    description = "FanWunMing Simplified-to-Traditional Chinese serif fonts";
    homepage = "https://github.com/ayaka14732/FanWunMing";
    license = licenses.ofl;

    longDescription = ''
      Provides FanWunMing in seven weights, a context-sensitive
      Simplified-to-Traditional Chinese serif font family derived from
      GenYoMin using OpenCC conversion rules.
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

    install -Dm444 -t $out/share/fonts/truetype/ayaka14732 \
      FanWunMing-B.ttf \
      FanWunMing-EL.ttf \
      FanWunMing-H.ttf \
      FanWunMing-L.ttf \
      FanWunMing-M.ttf \
      FanWunMing-R.ttf \
      FanWunMing-SB.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "繁媛明朝";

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
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      styles = [
        "serif"
        "song"
      ];

      vendor = "ayaka14732";
    };
  };
}
