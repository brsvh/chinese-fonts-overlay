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

  pname = "xianerti";
  version = "5.00";

  src = fetchurl {
    hash = "sha256-hKZcbdwzkQJP7+Hjsrg5XiFTnnHPUlJe8KT7b4+n3jU=";
    url = "https://hellofonts.oss-cn-beijing.aliyuncs.com/%E8%B4%A4%E4%BA%8C%E4%BD%93/5.00/LQXianEr.ttf";
  };

  meta = {
    description = "XianErTi playful handwritten Simplified Chinese TrueType font";
    homepage = "http://www.hanyi.com.cn/productdetail.php?id=3102";
    license = licenses.hanyi-xianerti-license;

    longDescription = ''
      Provides XianErTi (LQXianEr.ttf), a playful handwritten Simplified
      Chinese TrueType font jointly released by Beijing Longquan Monastery
      Animation Center and Hanyi Fonts.

      The joint release announcement permits free personal and commercial
      use, while prohibiting modifying or deriving from the font file,
      reselling the font, or unauthorized trademark registration and
      embedding. Because the Hanyi product page does not publish a full
      redistribution license text, this package is marked
      non-redistributable.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = false;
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

    install -Dm444 ${src} \
      $out/share/fonts/truetype/hanyi/LQXianEr.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "贤二体";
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
        "kj"
        "kwm"
        "lb"
        "li"
        "lij"
        "mfe"
        "mg"
        "mjw"
        "ms"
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
        "zh-cn"
        "zh-sg"
        "zu"
      ];
      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "note";

          text = ''
            本字体由北京龙泉寺动漫中心与汉仪字库联合免费商用发布；不得修改字体文件、制作衍生字体、直接转售或擅自用于商标注册。

            因汉仪官网商品页未单独刊登完整许可全文，本包保守标记为不可再分发且不默认开放嵌入式使用；大规模商用或软件／设备嵌入前请向版权方核实最新授权范围。
          '';

          url = "http://www.hanyi.com.cn/productdetail.php?id=3102";
        }
      ];

      styles = [
        "art"
        "handwritten"
      ];

      vendor = "hanyi";
    };
  };
}
