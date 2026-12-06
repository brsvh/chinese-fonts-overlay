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

  pname = "lxgw-neo-zhisong-screen";
  version = "26.11.11";

  screenSrc = fetchurl {
    hash = "sha256-o4IM85zmqthgCI5/Enq3d6y0EnvAZBChuBn0OPt6W2M=";
    url = "https://github.com/lxgw/LxgwNeoXiZhi-Screen/releases/download/${version}/LXGWNeoZhiSongScreen.ttf";
  };

  screenFullSrc = fetchurl {
    hash = "sha256-n0T4Dh/5d7DotJ0HTds4/zrNbLxEpauuP+W+6MCWOq0=";
    url = "https://github.com/lxgw/LxgwNeoXiZhi-Screen/releases/download/${version}/LXGWNeoZhiSongScreenFull.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-2vkThtb5pqeOTnNsDAA3XK4wIUrFwdqyR58KBfy2Pt0=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwNeoXiZhi-Screen/${version}/IPA_Font_License_Agreement_v1.0.txt";
  };

  noticesSrc = fetchurl {
    hash = "sha256-2OA/tsS+IdRXN3CB7m8f7q8wEFEs+pdzAlzijX7mgSE=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwNeoXiZhi-Screen/${version}/licenses_of_other_incorporated_fonts.txt";
  };

  readmeSrc = fetchurl {
    hash = "sha256-yjsob5sp/eDtuEwImjFO0mDaaqx6Rc/VidguHAvMa3A=";
    url = "https://raw.githubusercontent.com/lxgw/LxgwNeoXiZhi-Screen/${version}/README.md";
  };

  meta = {
    description = "LXGW Neo ZhiSong Screen Chinese screen-reading fonts";
    homepage = "https://github.com/lxgw/LxgwNeoXiZhi-Screen";
    license = licenses.ipa;

    longDescription = ''
      Provides LXGW Neo ZhiSong Screen and Screen Full, slightly bolder
      screen-reading variants of LXGW Neo ZhiSong with Roboto metrics.
      Screen Full supplements missing glyphs with IPAmj Mincho,
      HanaMinLite, Roboto, and Droid Sans Fallback.

      The IPA Font License 1.0 permits commercial use. Redistribution
      must preserve the license and provide a way to replace the font
      with the original IPA font; modified versions must use the same
      license.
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
    version
    ;

  dontUnpack = true;

  srcs = [
    screenSrc
    screenFullSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/lxgw
    docDir=$out/share/doc/${pname}
    install -Dm444 ${screenSrc} $fontDir/LXGWNeoZhiSongScreen.ttf
    install -Dm444 ${screenFullSrc} $fontDir/LXGWNeoZhiSongScreenFull.ttf
    install -Dm444 ${licenseSrc} $docDir/IPA_Font_License_Agreement_v1.0.txt
    install -Dm444 ${noticesSrc} $docDir/licenses_of_other_incorporated_fonts.txt
    install -Dm444 ${readmeSrc} $docDir/README.md

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "霞鹜新致宋 屏幕阅读版";

      languages = [
        "aa"
        "ab"
        "af"
        "agr"
        "ak"
        "an"
        "ast"
        "av"
        "ay"
        "ayc"
        "az-az"
        "ba"
        "be"
        "bem"
        "ber-dz"
        "bg"
        "bi"
        "bin"
        "bm"
        "br"
        "bs"
        "bua"
        "ca"
        "ce"
        "ch"
        "chm"
        "cmn"
        "co"
        "crh"
        "cs"
        "csb"
        "cu"
        "cv"
        "cy"
        "da"
        "de"
        "dsb"
        "ee"
        "el"
        "en"
        "eo"
        "es"
        "et"
        "eu"
        "fat"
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
        "hak"
        "haw"
        "ho"
        "hr"
        "hsb"
        "ht"
        "hu"
        "hz"
        "ia"
        "id"
        "ie"
        "ig"
        "ik"
        "io"
        "is"
        "it"
        "ja"
        "kaa"
        "kab"
        "ki"
        "kj"
        "kk"
        "kl"
        "ko"
        "kr"
        "ku-am"
        "ku-tr"
        "kum"
        "kv"
        "kw"
        "kwm"
        "ky"
        "la"
        "lb"
        "lez"
        "lg"
        "li"
        "lij"
        "lis"
        "ln"
        "lt"
        "lv"
        "lzh"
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
        "nan"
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
        "nv"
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
        "sah"
        "sc"
        "sco"
        "se"
        "sel"
        "sg"
        "sgs"
        "sh"
        "shs"
        "sk"
        "sl"
        "sm"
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
        "tg"
        "tk"
        "tn"
        "to"
        "tpi"
        "tr"
        "ts"
        "tt"
        "tw"
        "ty"
        "tyv"
        "uk"
        "unm"
        "uz"
        "ve"
        "vi"
        "vo"
        "vot"
        "wa"
        "wae"
        "wen"
        "wo"
        "xh"
        "yap"
        "yo"
        "yuw"
        "za"
        "zh-cn"
        "zh-sg"
        "zh-tw"
        "zu"
      ];

      licenseCost = "free";

      notices = [
        {
          level = "important";

          text = ''
            嵌入软件、网页或设备并分发本字体时，须遵守 IPA 1.0 的衍生字体再分发条款：提供许可、所需的字体及开发文件，并提供让用户恢复原始 IPA 字体的方法。仅用于 PDF 等文档的显示或打印嵌入适用不同条款。
          '';

          url = "https://github.com/lxgw/lxgw/blob/main/documents/xizhi_embedding_instructions.md";
        }
      ];

      styles = [
        "serif"
        "song"
      ];

      vendor = "lxgw";
    };
  };
}
