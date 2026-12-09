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

  pname = "maoken-flyflower-song";
  version = "2.70";

  src = fetchurl {
    hash = "sha256-FjRFch2a0ulxBITUvqYg95WKXWxXocgQ9lwVuT702fw=";
    url = "https://github.com/Skr-ZERO/FlyFlowerSong/releases/download/${version}/FlyFlowerSong-Regular.otf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-UUuAFOskNw3EdGei9ENN5ZbKfs8Z/cvYmh+kHusHWPY=";
    url = "https://raw.githubusercontent.com/Skr-ZERO/FlyFlowerSong/${version}/README.md";
  };

  meta = {
    description = "FlyFlower Song Simplified Chinese serif font";
    homepage = "https://github.com/Skr-ZERO/FlyFlowerSong";
    license = licenses.flyflower-song-license;

    longDescription = ''
      Provides FlyFlower Song, a Simplified Chinese serif font adapted
      from Hanazono Mincho and GlyphWiki data to mainland Chinese glyph
      standards by Skr-ZERO.

      Licensed under GlyphWiki terms with additional author restrictions
      prohibiting standalone or gated sale, illegal use, and reuse of the
      FlyFlower name in derivatives.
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

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/opentype/maoken
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/FlyFlowerSong-Regular.otf
    install -Dm444 ${licenseSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "飞花宋体";

      languages = [
        "aa"
        "af"
        "agr"
        "an"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "be"
        "bem"
        "ber-dz"
        "bg"
        "bi"
        "bm"
        "br"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "co"
        "crh"
        "cs"
        "csb"
        "cy"
        "da"
        "de"
        "dsb"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "ff"
        "fi"
        "fil"
        "fj"
        "fo"
        "fr"
        "fur"
        "fy"
        "ga"
        "gd"
        "gl"
        "gn"
        "gv"
        "ha"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "kaa"
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "kr"
        "ku-tr"
        "kum"
        "kw"
        "kwm"
        "ky"
        "la"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lt"
        "lv"
        "mfe"
        "mg"
        "mh"
        "mhr"
        "mi"
        "miq"
        "mjw"
        "mk"
        "mn-mn"
        "mo"
        "ms"
        "mt"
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
        "ny"
        "oc"
        "om"
        "os"
        "pap-an"
        "pap-aw"
        "pl"
        "pt"
        "qu"
        "quz"
        "rif"
        "rm"
        "rn"
        "ro"
        "ru"
        "rw"
        "sc"
        "sco"
        "se"
        "sel"
        "sg"
        "sk"
        "sl"
        "sma"
        "smj"
        "smn"
        "sms"
        "sn"
        "sq"
        "sr"
        "ss"
        "st"
        "sv"
        "sw"
        "szl"
        "tk"
        "tn"
        "tpi"
        "tr"
        "ts"
        "tt"
        "tyv"
        "uk"
        "unm"
        "uz"
        "ve"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
        "xh"
        "yap"
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "note";

          text = ''
            本字体基于字形维基（GlyphWiki）许可并附带作者条款，允许免费商用、分享与嵌入，但禁止作为商品售卖或变相收费（含积分下载、捆绑售卖、设置权限门槛等）、禁止用于违法违规场景，且衍生字体名称不得包含「飞花」「FlyFlower」。
          '';
          url = "https://github.com/Skr-ZERO/FlyFlowerSong/blob/2.70/README.md";
        }
      ];

      styles = [
        "serif"
        "song"
      ];

      vendor = "maoken";
    };
  };
}
