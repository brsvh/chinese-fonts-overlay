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

  pname = "fancytype-boutique-bitmap-9x9-fun";
  version = "1.93";

  src = fetchurl {
    hash = "sha256-2mVuJseBdm5PF7qVFumSMBRvJA7zvA8QQGrMNYSA+Sg=";
    url = "https://github.com/scott0107000/BoutiqueBitmap9x9/releases/download/${version}/BoutiqueBitmap9x9_${version}.zip";
  };

  meta = {
    description = "BoutiqueBitmap 9x9 Fun stylized pixel display fonts";
    homepage = "https://github.com/scott0107000/BoutiqueBitmap9x9";
    license = licenses.ofl;

    longDescription = ''
      Provides the 3D, Blur, Circle Dot, Gradient, and Square Dot
      stylized pixel variants of BoutiqueBitmap 9x9 from Luke Liu.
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

  unpackPhase = ''
    runHook preUnpack

    unzip -q $src \
      FUN/BoutiqueBitmap9x9_3D.ttf \
      FUN/BoutiqueBitmap9x9_Blur.ttf \
      FUN/BoutiqueBitmap9x9_Circle_Dot.ttf \
      FUN/BoutiqueBitmap9x9_Gradient.ttf \
      FUN/BoutiqueBitmap9x9_Square_Dot.ttf \
      OFL.txt

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/fancytype \
      FUN/BoutiqueBitmap9x9_3D.ttf \
      FUN/BoutiqueBitmap9x9_Blur.ttf \
      FUN/BoutiqueBitmap9x9_Circle_Dot.ttf \
      FUN/BoutiqueBitmap9x9_Gradient.ttf \
      FUN/BoutiqueBitmap9x9_Square_Dot.ttf
    install -Dm444 -t $out/share/doc/${pname} OFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "精品點陣體 9×9 變化字型";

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
        "art"
        "sans"
      ];

      vendor = "fancytype";
    };
  };
}
