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

  pname = "slidefont-foxi";
  version = "0-unstable-2023-08-02";
  rev = "e6a0d2bcef0501849178b8c55047d80e26c6fedb";

  src = fetchurl {
    hash = "sha256-uMWcfN24cjqPnFPOC9KpSdECQd3IhWnBy7DrTYiYYdI=";
    url = "https://raw.githubusercontent.com/maoken-fonts/slidefont/${rev}/fonts/Slidefu-Regular.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-HcFmGKf98YseR3bgfQROgYmaT00QQ2G9vDrkiwXuOlA=";
    url = "https://raw.githubusercontent.com/maoken-fonts/slidefont/${rev}/OFL.txt";
  };

  meta = {
    description = "SlideFont Foxi Chinese calligraphy font";
    homepage = "https://github.com/maoken-fonts/slidefont";
    license = licenses.ofl;

    longDescription = ''
      Provides SlideFont Foxi (Slidefu-Regular.ttf), a relaxed brush
      calligraphy Chinese font from SlideFont open-sourced under SIL OFL
      1.1 via official authorization.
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

    fontDir=$out/share/fonts/truetype/slidefont
    docDir=$out/share/doc/${pname}
    install -Dm444 ${src} $fontDir/Slidefu-Regular.ttf
    install -Dm444 ${licenseSrc} $docDir/OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "演示佛系体";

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
        "zh-cn"
        "zh-sg"
        "zu"
      ];

      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            本字体由演示字体（SlideFont）通过书面委托书授权开源社区以 SIL OFL 1.1 协议公开发布。
          '';
          url = "https://github.com/maoken-fonts/slidefont/blob/e6a0d2bcef0501849178b8c55047d80e26c6fedb/README.md";
        }
      ];

      styles = [
        "cal"
        "handwritten"
      ];

      vendor = "slidefont";
    };
  };
}
