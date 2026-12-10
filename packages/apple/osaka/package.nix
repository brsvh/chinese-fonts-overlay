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

  pname = "apple-osaka";
  version = "3.00";

  src1 = fetchurl {
    hash = "sha256-JhRVYyFMKxcYMVPIM1/tvJrq7Ad9umnq3Xwnh4fsKiQ=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/8f949197ca2a7e9bd52d92024ca93220c20e5245.zip";
  };

  src2 = fetchurl {
    hash = "sha256-ARy4CknP4Y1RFKBcVlFjyPIhJLEvW/0MCJ6JfOtvKy8=";
    url = "https://updates.cdn-apple.com/2025/mobileassets/072-04650/9FABB3FE-D4A6-4563-8CCE-20B5E692A0C9/com_apple_MobileAsset_Font8/b378852dc852f7acc7b2f3a7617dcbf4d5b69d78.zip";
  };

  meta = {
    description = "Apple Osaka Japanese sans-serif and monospace font family";
    homepage = "https://support.apple.com/en-us/120414";
    license = licenses.apple-macos-sla;

    longDescription = ''
      Provides Apple-distributed Osaka Japanese sans-serif and monospace font family.

      Obtain a valid license under the Software License Agreement for
      macOS before use. Use these fonts only while running macOS on
      Apple-branded hardware, check per-font embedding restrictions
      before embedding, and do not redistribute the font files or
      publish them through a binary cache.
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
    version
    ;

  nativeBuildInputs = [
    unzip
  ];

  srcs = [
    src1
    src2
  ];

  unpackPhase = ''
    runHook preUnpack

    unzip -oq ${src1} 'AssetData/*' -d .
    unzip -oq ${src2} 'AssetData/*' -d .

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/apple \
      AssetData/Osaka.ttf \
      AssetData/OsakaMono.ttf

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "Osaka";

      languages = [
        "bem"
        "bg"
        "fj"
        "ho"
        "ia"
        "io"
        "ja"
        "kj"
        "kum"
        "kwm"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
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

      licenseCost = "paid";

      notices = [
        {
          level = "caution";

          text = ''
            Apple 字体是专有软件，受 Software License Agreement for macOS 约束。这个仓库只提供本地构建与安装表达式，不授予额外使用或再分发权利。

            相关限制可以概括为：您只能在运行 macOS 的 Apple 品牌计算机上使用它们，且文档嵌入须遵循各字体文件附带的嵌入限制。
          '';
        }
      ];

      styles = [
        "hei"
        "mono"
        "sans"
      ];

      vendor = "apple";
    };
  };
}
