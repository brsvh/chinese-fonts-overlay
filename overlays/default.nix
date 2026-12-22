{
  chinese-fonts-overlay-lib,
  projectRoot,
  ...
}:
final: prev:
let
  inherit (chinese-fonts-overlay-lib)
    filterDerivations
    ;

  inherit (final)
    lndir
    stdenvNoCC
    ;

  lib = prev.lib.extend (
    _: prevAttrs: {
      licenses =
        prevAttrs.licenses
        // chinese-fonts-overlay-lib.licenses;
    }
  );

  inherit (lib)
    all
    elem
    escapeShellArgs
    makeScope
    packagesFromDirectoryRecursive
    removeAttrs
    ;

  mkFontCollection =
    scope: pname: condition:
    let
      members = filterDerivations condition scope;
    in
    stdenvNoCC.mkDerivation {
      inherit
        pname
        ;

      dontUnpack = true;

      installPhase = ''
        runHook preInstall

        mkdir -p "$out"

        for drv in ${escapeShellArgs members}; do
          ${lndir}/bin/lndir -silent "$drv" "$out"
        done

        runHook postInstall
      '';

      meta = {
        description = "Composed font collection (${pname})";

        redistributable = all (
          member:
          (member.meta.redistributable or false) == true
        ) members;
      };

      passthru = {
        fontMembers = members;
        isFontAggregate = true;
      };

      version = "0";
    };

  mkVendorPackages =
    vendor:
    let
      packages = packagesFromDirectoryRecursive {
        inherit (final)
          callPackage
          newScope
          ;

        directory = projectRoot + "/packages/${vendor}";
      };
    in
    packages
    // {
      combine = mkFontCollection packages "${vendor}-fonts";
      combine' = mkFontCollection packages;
    };

  alibabaPackages = mkVendorPackages "alibaba";

  alimamaPackages = mkVendorPackages "alimama";

  amorepacificPackages = mkVendorPackages "amorepacific";

  applePackages = mkVendorPackages "apple";

  ayaka14732Packages = mkVendorPackages "ayaka14732";

  babelstoneHanPackages = with babelstonePackages; [
    erjian-1
    erjian-2
    han
    han-pua
  ];

  babelstoneJurchenPackages =
    with babelstonePackages; [
      jurchen-beijing
      jurchen-berlin
      jurchen-small
      jurchen-tianyige
      jurchen-toyo-bunko
    ];

  babelstoneKhitanPackages =
    with babelstonePackages; [
      khitan-large-glyphs
      khitan-seal-glyphs
      khitan-seals
      khitan-small-linear
      khitan-small-seal
    ];

  babelstoneOghamPackages =
    with babelstonePackages; [
      ogham
      ogham-bound
      ogham-fixed
      ogham-lithic
      ogham-pictish
      ogham-special
      ogham-stemless
    ];

  babelstonePackages = mkVendorPackages "babelstone";

  babelstonePhagspaPackages =
    with babelstonePackages; [
      phagspa-book
      phagspa-seal
      phagspa-tibetan-a
      phagspa-tibetan-b
    ];

  babelstoneRunicPackages =
    with babelstonePackages; [
      moon-runes
      runic
      runic-beagnoth
      runic-beorhtnoth
      runic-beorhtric
      runic-beowulf
      runic-berhtwald
      runic-byrhtferth
      runic-dotted
      runic-elder-futhark
      runic-long-branch
      runic-norn
      runic-norse
      runic-ruled
      runic-short-twig
      runic-staveless
      runic-staveless-ruled
    ];

  babelstoneSymbolsPackages =
    with babelstonePackages; [
      commons
      flags
      flags-pua
      maritime
      mayan-numerals
      pseudographica
      pseudographica-colour
      xiangqi
      xiangqi-colour
    ];

  babelstoneTangutPackages =
    with babelstonePackages; [
      tangut-components
      tangut-hxm2004
      tangut-kyc2006
      tangut-lfw1986
      tangut-lfw1986x
      tangut-lfw1997
      tangut-nishida1966
      tangut-sofronov1968
      tangut-wenhai
      tangut-whyjindex
      tangut-yinchuan
      tangut-yinchuan-inverse
    ];

  bookkPackages = mkVendorPackages "bookk";

  buttaiwanBpmfPackages = with buttaiwanPackages; [
    bpmf-genryumin
    bpmf-gensekigothic
    bpmf-gensenrounded
    bpmf-genwanmin
    bpmf-genyogothic
    bpmf-genyomin
    bpmf-huninn
    bpmf-iansui
    bpmf-special
    bpmf-zihikaistd
    bpmf-zihisans
    bpmf-zihiserif
  ];

  buttaiwanPackages = mkVendorPackages "buttaiwan";

  buttaiwanTaigiPackages = with buttaiwanPackages; [
    taigi-genryumin
    taigi-gensekigothic
    taigi-gensenrounded
    taigi-genwanmin
    taigi-huninn
    taigi-iansui
    taigi-kaistd
  ];

  buttaiwanVfPackages = with buttaiwanPackages; [
    lesson-one-vf
  ];

  bytedancePackages = mkVendorPackages "bytedance";

  chenyuPackages = mkVendorPackages "chenyu";

  chillJinshuPackages = with chilltypePackages; [
    chill-jinshu-mincho-b1
    chill-jinshu-mincho-b1-soft
    chill-jinshu-mincho-b2
    chill-jinshu-mincho-b2-soft
    chill-jinshu-mincho-jp
    chill-jinshu-song
    chill-jinshu-song-pro
    chill-jinshu-song-tc
  ];

  chillMovableTypePackages =
    with chilltypePackages; [
      chill-huo-fang-kai
      chill-huo-fang-song
      chill-huo-gothic
      chill-huo-kai
      chill-huo-song
    ];

  chilltypePackages = mkVendorPackages "chilltype";

  chilltypeVfPackages = with chilltypePackages; [
    chill-din-gothic-vf
    chill-din-vf
    chill-duan-sans-vf
  ];

  chironPackages = mkVendorPackages "chiron";

  chironVfPackages = with chironPackages; [
    chiron-go-round-tc-vf
    chiron-hei-hk-vf
    chiron-sung-hk-vf
    zev-hei-tc-f
    zev-hei-tc-n
  ];

  chncwkPackages = mkVendorPackages "chncwk";

  chosunPackages = mkVendorPackages "chosun";

  ctexPackages = mkVendorPackages "ctex";

  cubic11Packages = mkVendorPackages "cubic11";

  cwtexPackages = mkVendorPackages "cwtex";

  dingtalkPackages = mkVendorPackages "dingtalk";

  douyuPackages = mkVendorPackages "douyu";

  fancytypePackages = mkVendorPackages "fancytype";

  fontdasuPackages = mkVendorPackages "fontdasu";

  foundertypePackages = mkVendorPackages "foundertype";

  foundertypeCtexPackages =
    with foundertypePackages; [
      fzfangsong
      fzheiti
      fzkaiti
      fzlishu
      fzshusong
      fzxiaobiaosong
      fzxiheiyi
      fzxiyuan
      fzzhunyuan
    ];

  fusionPixelPackages = with takwolfPackages; [
    fusion-pixel-10px-monospaced
    fusion-pixel-10px-proportional
    fusion-pixel-12px-monospaced
    fusion-pixel-12px-proportional
    fusion-pixel-8px-monospaced
    fusion-pixel-8px-proportional
  ];

  fusionPokePixelPackages = with takwolfPackages; [
    fusion-poke-pixel-narrow
    fusion-poke-pixel-normal
    fusion-poke-pixel-small
  ];

  isPaidFont =
    drv:
    (drv.chinese-fonts-overlay-pages.licenseCost
      or null
    ) == "paid";

  gyeonggiPackages = mkVendorPackages "gyeonggi";

  hankyorehPackages = mkVendorPackages "hankyoreh";

  hanwangPackages = mkVendorPackages "hanwang";

  hanyiPackages = mkVendorPackages "hanyi";

  harmonyosSansPackages = with huaweiPackages; [
    harmonyos-sans
    harmonyos-sans-naskh-arabic
    harmonyos-sans-naskh-arabic-ui
    harmonyos-sans-sc
    harmonyos-sans-tc
  ];

  harmonyosSansVfPackages = with huaweiPackages; [
    harmonyos-sans-naskh-arabic-ui-vf
    harmonyos-sans-naskh-arabic-vf
    harmonyos-sans-sc-vf
    harmonyos-sans-tc-vf
    harmonyos-sans-vf
  ];

  huaweiPackages = mkVendorPackages "huawei";

  huayuanPackages = mkVendorPackages "huayuan";

  huozicoolPackages = mkVendorPackages "huozicool";

  ichitenfontPackages = mkVendorPackages "ichitenfont";

  itoPackages = mkVendorPackages "ito";

  jasonhandwritingPackages = mkVendorPackages "jasonhandwriting";

  jikaseiPackages = mkVendorPackages "jikasei";

  justfontPackages = mkVendorPackages "justfont";

  kinghwaOldsongPackages = with huozicoolPackages; [
    kinghwa-oldsong
    kinghwa-oldsong-gb
    kinghwa-oldsong-gj
    kinghwa-oldsong-i
    kinghwa-oldsong-lt
    kinghwa-oldsong-mn
  ];

  kingnamPackages = mkVendorPackages "kingnam";

  kopusPackages = mkVendorPackages "kopus";

  kpipaPackages = mkVendorPackages "kpipa";

  linePackages = mkVendorPackages "line";

  lingdongPackages = mkVendorPackages "lingdong";

  lxgwPackages = mkVendorPackages "lxgw";

  maokenPackages = mkVendorPackages "maoken";

  maokenVfPackages = with maokenPackages; [
    frex-sans-gb-vf
  ];

  microsoftPackages =
    let
      packageScope = makeScope final.newScope (
        self:
        let
          packages = packagesFromDirectoryRecursive {
            inherit (self)
              callPackage
              newScope
              ;

            directory = projectRoot + /packages/microsoft;
          };
        in
        packages
        // {
          mkMicrosoftFontDerivation = packages.builder;
        }
      );

      allPackages = removeAttrs packageScope [
        "builder"
        "callPackage"
        "mkMicrosoftFontDerivation"
        "newScope"
        "overrideScope"
        "packages"
      ];

      fontPackages = removeAttrs allPackages [
        "windows-fonts"
      ];
    in
    allPackages
    // {
      combine = mkFontCollection fontPackages "windows-fonts";

      combine' = mkFontCollection fontPackages;
    };

  miiillerPackages = mkVendorPackages "miiiller";

  naverHandwritingPackages = with naverPackages; [
    nanum-abbaeuiyeonaepyeonji
    nanum-abbageurssi
    nanum-agisarangce
    nanum-ainmamsongeurssi
    nanum-ajummajayu
    nanum-amseutereudam
    nanum-anssangce
    nanum-areumdeuriggocnamu
    nanum-baeeunhyece
    nanum-baegeuieuiceonsa
    nanum-banjjagbanjjagbyeor
    nanum-bareunhipi
    nanum-bareunjeongsin
    nanum-bbanggunimamsongeurssi
    nanum-beodeunamu
    nanum-beomsomce
    nanum-bisangce
    nanum-buggeugseong
    nanum-bujangnimnuncice
    nanum-ceorpirgeurssi
    nanum-codingheuimang
    nanum-dacaesarang
    nanum-daegwangyuri
    nanum-daehanmingugyeorsace
    nanum-dahaengce
    nanum-dajince
    nanum-dareuigwedo
    nanum-dasisijaghae
    nanum-ddaagdandan
    nanum-ddaddeushanjagbyeor
    nanum-ddaregeeommaga
    nanum-ddobagddobag
    nanum-donghwaddobag
    nanum-dunggeuninyeon
    nanum-eommasarang
    nanum-eonggeongkwice
    nanum-euimiissneunhangeur
    nanum-gangbujangnimce
    nanum-ganginhanwiro
    nanum-garamyeonggoc
    nanum-garmaesgeur
    nanum-geumeunbohwa
    nanum-ggeuteumeorice
    nanum-ggocnaeeum
    nanum-gibbeumbarkeum
    nanum-gimyuice
    nanum-godiganigogoding
    nanum-gomsince
    nanum-goryeogeurggor
    nanum-gyurieuiirgi
    nanum-haengboghandobi
    nanum-hanadoeeosongeurssi
    nanum-hanasongeurssi
    nanum-hanyunce
    nanum-harabeojieuinanum
    nanum-haramce
    nanum-heuimangnuri
    nanum-heuinggorisuri
    nanum-himnaeraneunmarbodan
    nanum-hyejunce
    nanum-hyeogice
    nanum-hyonamneurhwaiting
    nanum-jabusimjiu
    nanum-jangmice
    nanum-jarhagoisseo
    nanum-jeomggorce
    nanum-jeongeunce
    nanum-jinjubaggyeongace
    nanum-junghagsaeng
    nanum-kargugsu
    nanum-kokoce
    nanum-magoce
    nanum-masissneunce
    nanum-minisongeurssi
    nanum-miraenamu
    nanum-mongdor
    nanum-mugunghwa
    nanum-mujinjangce
    nanum-naeuianaesongeurssi
    nanum-namujeongweon
    nanum-naneunigyeonaenda
    nanum-neurisneurisce
    nanum-noryeoghaneundongheui
    nanum-oeharmeonigeurssi
    nanum-oensonjabidoyebbeo
    nanum-ogbice
    nanum-sanghaecanmice
    nanum-saranghaeadeur
    nanum-seace
    nanum-segyejeoginhangeur
    nanum-sehwace
    nanum-seongsirce
    nanum-sinhonbubu
    nanum-siugwiyeoweo
    nanum-sobanggwaneuigido
    nanum-somice
    nanum-sonpyeonjice
    nanum-sujubeundaehagsaeng
    nanum-uriddarsongeurssi
    nanum-wairdeu
    nanum-yacaejangsubaeggeumrye
    nanum-yageunhaneungimjuim
    nanum-yebbeunmingyeongce
    nanum-yedangce
    nanum-yeonjice
    nanum-yeorahobeuibanjjagim
    nanum-yeoreumgeurssi
    nanum-yeorirce
    nanum-yuniddingddangddingddang
  ];

  naverPackages = mkVendorPackages "naver";

  oppoPackages = mkVendorPackages "oppo";

  projectccsPackages = mkVendorPackages "projectccs";

  retroPixelPackages = with takwolfPackages; [
    retro-pixel-arcade
    retro-pixel-cute-mono
    retro-pixel-cute-prop
    retro-pixel-petty-5h
    retro-pixel-petty-5x5
    retro-pixel-thick
  ];

  ridiPackages = mkVendorPackages "ridi";

  slidefontPackages = mkVendorPackages "slidefont";

  takushunPackages = mkVendorPackages "takushun";

  takushunVfPackages = with takushunPackages; [
    wenyuan-rounded-sc-vf
    wenyuan-sans-sc-flex-vf
    wenyuan-sans-sc-vf
    wenyuan-serif-sc-vf
  ];

  takwolfPackages = mkVendorPackages "takwolf";

  tanukiPackages = mkVendorPackages "tanuki";

  taobaoPackages = mkVendorPackages "taobao";

  tianhengPackages = mkVendorPackages "tianheng";

  trionestypePackages = mkVendorPackages "trionestype";

  tsangertypePackages = mkVendorPackages "tsangertype";

  wenquanyiPackages = mkVendorPackages "wenquanyi";

  xiaomiPackages = mkVendorPackages "xiaomi";

  yoondesignPackages = mkVendorPackages "yoondesign";

  zcoolPackages = mkVendorPackages "zcool";

  zevacodePackages = with chironPackages; [
    zevacode-cascode
    zevacode-cascode-nf
    zevacode-casmono
    zevacode-casmono-nf
    zevacode-gima
    zevacode-gima-semicondensed
    zevacode-gimaspace-arg
    zevacode-gimaspace-arg-nf
    zevacode-gimaspace-neo
    zevacode-gimaspace-neo-nf
    zevacode-jetmono
    zevacode-jetmono-nl
  ];

  zevacodeVfPackages = with chironPackages; [
    zevacode-cascode-vf
    zevacode-casmono-vf
    zevacode-gimaspace-arg-vf
    zevacode-gimaspace-neo-vf
    zevacode-jetmono-vf
  ];
in
{
  inherit
    alibabaPackages
    alimamaPackages
    amorepacificPackages
    applePackages
    ayaka14732Packages
    babelstonePackages
    bookkPackages
    buttaiwanPackages
    bytedancePackages
    chenyuPackages
    chilltypePackages
    chironPackages
    chncwkPackages
    chosunPackages
    ctexPackages
    cubic11Packages
    cwtexPackages
    dingtalkPackages
    douyuPackages
    fancytypePackages
    fontdasuPackages
    foundertypePackages
    gyeonggiPackages
    hankyorehPackages
    hanwangPackages
    hanyiPackages
    huaweiPackages
    huayuanPackages
    huozicoolPackages
    ichitenfontPackages
    itoPackages
    jasonhandwritingPackages
    jikaseiPackages
    justfontPackages
    kingnamPackages
    kopusPackages
    kpipaPackages
    lib
    linePackages
    lingdongPackages
    lxgwPackages
    maokenPackages
    microsoftPackages
    miiillerPackages
    naverPackages
    oppoPackages
    projectccsPackages
    ridiPackages
    slidefontPackages
    takushunPackages
    takwolfPackages
    tanukiPackages
    taobaoPackages
    tianhengPackages
    trionestypePackages
    tsangertypePackages
    wenquanyiPackages
    xiaomiPackages
    yoondesignPackages
    zcoolPackages
    ;

  inherit (microsoftPackages)
    windows-fonts
    ;

  alibaba-fonts = alibabaPackages.combine (_: true);

  alimama-fonts = alimamaPackages.combine (_: true);

  amorepacific-fonts =
    amorepacificPackages.combine
      (_: true);

  apple-fonts = applePackages.combine (_: true);

  ayaka14732-fonts = ayaka14732Packages.combine (
    _: true
  );

  babelstone-fonts = babelstonePackages.combine (
    _: true
  );

  babelstone-han-fonts =
    babelstonePackages.combine' "babelstone-han-fonts"
      (drv: elem drv babelstoneHanPackages);

  babelstone-jurchen-fonts =
    babelstonePackages.combine'
      "babelstone-jurchen-fonts"
      (drv: elem drv babelstoneJurchenPackages);

  babelstone-khitan-fonts =
    babelstonePackages.combine'
      "babelstone-khitan-fonts"
      (drv: elem drv babelstoneKhitanPackages);

  babelstone-ogham-fonts =
    babelstonePackages.combine'
      "babelstone-ogham-fonts"
      (drv: elem drv babelstoneOghamPackages);

  babelstone-phagspa-fonts =
    babelstonePackages.combine'
      "babelstone-phagspa-fonts"
      (drv: elem drv babelstonePhagspaPackages);

  babelstone-runic-fonts =
    babelstonePackages.combine'
      "babelstone-runic-fonts"
      (drv: elem drv babelstoneRunicPackages);

  babelstone-symbols-fonts =
    babelstonePackages.combine'
      "babelstone-symbols-fonts"
      (drv: elem drv babelstoneSymbolsPackages);

  babelstone-tangut-fonts =
    babelstonePackages.combine'
      "babelstone-tangut-fonts"
      (drv: elem drv babelstoneTangutPackages);

  bookk-fonts = bookkPackages.combine (_: true);

  buttaiwan-bpmf-fonts =
    buttaiwanPackages.combine' "buttaiwan-bpmf-fonts"
      (drv: elem drv buttaiwanBpmfPackages);

  buttaiwan-fonts = buttaiwanPackages.combine (
    _: true
  );

  buttaiwan-taigi-fonts =
    buttaiwanPackages.combine' "buttaiwan-taigi-fonts"
      (drv: elem drv buttaiwanTaigiPackages);

  buttaiwan-vf-fonts =
    buttaiwanPackages.combine' "buttaiwan-vf-fonts"
      (drv: elem drv buttaiwanVfPackages);

  bytedance-fonts = bytedancePackages.combine (
    _: true
  );

  chenyu-fonts = chenyuPackages.combine (_: true);

  chill-jinshu-fonts =
    chilltypePackages.combine' "chill-jinshu-fonts"
      (drv: elem drv chillJinshuPackages);

  chill-movable-type-fonts =
    chilltypePackages.combine'
      "chill-movable-type-fonts"
      (drv: elem drv chillMovableTypePackages);

  chilltype-fonts = chilltypePackages.combine (
    _: true
  );

  chilltype-vf-fonts =
    chilltypePackages.combine' "chilltype-vf-fonts"
      (drv: elem drv chilltypeVfPackages);

  chiron-fonts = chironPackages.combine (_: true);

  chiron-vf-fonts =
    chironPackages.combine' "chiron-vf-fonts"
      (drv: elem drv chironVfPackages);

  chncwk-fonts = chncwkPackages.combine (_: true);

  chosun-fonts = chosunPackages.combine (_: true);

  ctex-fonts = ctexPackages.combine (_: true);

  cubic11-fonts = cubic11Packages.combine (_: true);

  cwtex-fonts = cwtexPackages.combine (_: true);

  dingtalk-fonts = dingtalkPackages.combine (
    _: true
  );

  douyu-fonts = douyuPackages.combine (_: true);

  fancytype-fonts = fancytypePackages.combine (
    _: true
  );

  fontdasu-fonts = fontdasuPackages.combine (
    _: true
  );

  foundertype-ctex-fonts =
    foundertypePackages.combine'
      "foundertype-ctex-fonts"
      (drv: elem drv foundertypeCtexPackages);

  foundertype-fonts = foundertypePackages.combine (
    _: true
  );

  foundertype-gcu-fonts =
    foundertypePackages.combine'
      "foundertype-gcu-fonts"
      (
        drv:
        with lib.licenses;
        let
          license = drv.meta.license or null;
        in
        (license == foundertype-commercial-license)
        && !(isPaidFont drv)
      );

  foundertype-gpu-fonts =
    foundertypePackages.combine'
      "foundertype-gpu-fonts"
      (
        drv:
        with lib.licenses;
        let
          license = drv.meta.license or null;
        in
        (
          (license == foundertype-commercial-license)
          || (license == foundertype-family-license)
        )
        && !(isPaidFont drv)
      );

  foundertype-paid-fonts = foundertypePackages.combine' "foundertype-paid-fonts" isPaidFont;

  fusion-pixel-fonts =
    takwolfPackages.combine' "fusion-pixel-fonts"
      (drv: elem drv fusionPixelPackages);

  fusion-poke-pixel-fonts =
    takwolfPackages.combine' "fusion-poke-pixel-fonts"
      (drv: elem drv fusionPokePixelPackages);

  gyeonggi-fonts = gyeonggiPackages.combine (
    _: true
  );

  hankyoreh-fonts = hankyorehPackages.combine (
    _: true
  );

  hanwang-fonts = hanwangPackages.combine (_: true);

  hanyi-fonts = hanyiPackages.combine (_: true);

  harmonyos-sans-fonts =
    huaweiPackages.combine' "harmonyos-sans-fonts"
      (drv: elem drv harmonyosSansPackages);

  harmonyos-sans-vf-fonts =
    huaweiPackages.combine' "harmonyos-sans-vf-fonts"
      (drv: elem drv harmonyosSansVfPackages);

  huawei-fonts = huaweiPackages.combine (_: true);

  huayuan-fonts = huayuanPackages.combine (_: true);

  huozicool-fonts = huozicoolPackages.combine (
    _: true
  );

  ichitenfont-fonts = ichitenfontPackages.combine (
    _: true
  );

  ito-fonts = itoPackages.combine (_: true);

  jasonhandwriting-fonts =
    jasonhandwritingPackages.combine
      (_: true);

  jikasei-fonts = jikaseiPackages.combine (_: true);

  justfont-fonts = justfontPackages.combine (
    _: true
  );

  kinghwa-oldsong-fonts =
    huozicoolPackages.combine' "kinghwa-oldsong-fonts"
      (drv: elem drv kinghwaOldsongPackages);

  kingnam-fonts = kingnamPackages.combine (_: true);

  kopus-fonts = kopusPackages.combine (_: true);

  kpipa-fonts = kpipaPackages.combine (_: true);

  line-fonts = linePackages.combine (_: true);

  lingdong-fonts = lingdongPackages.combine (
    _: true
  );

  lxgw-fonts = lxgwPackages.combine (_: true);

  maoken-fonts = maokenPackages.combine (_: true);

  maoken-vf-fonts =
    maokenPackages.combine' "maoken-vf-fonts"
      (drv: elem drv maokenVfPackages);

  miiiller-fonts = miiillerPackages.combine (
    _: true
  );

  naver-fonts = naverPackages.combine (_: true);

  naver-handwriting-fonts =
    naverPackages.combine' "naver-handwriting-fonts"
      (drv: elem drv naverHandwritingPackages);

  oppo-fonts = oppoPackages.combine (_: true);

  projectccs-fonts = projectccsPackages.combine (
    _: true
  );

  retro-pixel-fonts =
    takwolfPackages.combine' "retro-pixel-fonts"
      (drv: elem drv retroPixelPackages);

  ridi-fonts = ridiPackages.combine (_: true);

  slidefont-fonts = slidefontPackages.combine (
    _: true
  );

  takushun-fonts = takushunPackages.combine (
    _: true
  );

  takushun-vf-fonts =
    takushunPackages.combine' "takushun-vf-fonts"
      (drv: elem drv takushunVfPackages);

  takwolf-fonts = takwolfPackages.combine (_: true);

  tanuki-fonts = tanukiPackages.combine (_: true);

  taobao-fonts = taobaoPackages.combine (_: true);

  tianheng-fonts = tianhengPackages.combine (
    _: true
  );

  trionestype-fonts = trionestypePackages.combine (
    _: true
  );

  tsangertype-fonts = tsangertypePackages.combine (
    _: true
  );

  tsangertype-gcu-fonts =
    tsangertypePackages.combine'
      "tsangertype-gcu-fonts"
      (
        drv:
        with lib.licenses;
        let
          license = drv.meta.license or null;
        in
        license == tsangertype-freefont-license
      );

  tsangertype-gpu-fonts =
    tsangertypePackages.combine'
      "tsangertype-gpu-fonts"
      (
        drv:
        with lib.licenses;
        let
          license = drv.meta.license or null;
        in
        (license == tsangertype-freefont-license)
        || (license == tsangertype-font-license)
      );

  wenquanyi-fonts = wenquanyiPackages.combine (
    _: true
  );

  xiaomi-fonts = xiaomiPackages.combine (_: true);

  yoondesign-fonts = yoondesignPackages.combine (
    _: true
  );

  zcool-fonts = zcoolPackages.combine (_: true);

  zevacode-fonts =
    chironPackages.combine' "zevacode-fonts"
      (drv: elem drv zevacodePackages);

  zevacode-vf-fonts =
    chironPackages.combine' "zevacode-vf-fonts"
      (drv: elem drv zevacodeVfPackages);
}
// import ./renamed.nix {
  inherit
    lib
    ;
}
