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

  pname = "ayaka14732-fanwun-ming-tw";
  version = "2.100";

  src = fetchurl {
    hash = "sha256-PgFTz1OhVw42M2I5MC/gKNg/wiJwst8oKIgbQOOkB00=";
    url = "https://github.com/ayaka14732/FanWunMing/releases/download/v${version}/FanWunMing-TW.zip";
  };

  meta = {
    description = "FanWunMing TW Simplified-to-Traditional Chinese serif fonts";
    homepage = "https://github.com/ayaka14732/FanWunMing";
    license = licenses.ofl;

    longDescription = ''
      Provides FanWunMing TW in seven weights, a Taiwan-standard variant
      of the context-sensitive Simplified-to-Traditional Chinese serif
      font family derived from GenYoMin.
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
      FanWunMing-TW-B.ttf \
      FanWunMing-TW-EL.ttf \
      FanWunMing-TW-H.ttf \
      FanWunMing-TW-L.ttf \
      FanWunMing-TW-M.ttf \
      FanWunMing-TW-R.ttf \
      FanWunMing-TW-SB.ttf
    install -Dm444 -t $out/share/doc/${pname} \
      LICENSE

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "繁媛明朝 TW";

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
