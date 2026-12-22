{
  lib,
  ...
}:
let
  inherit (lib)
    all
    assertMsg
    attrNames
    elem
    isAttrs
    isBool
    isList
    isString
    lessThan
    match
    removeAttrs
    sort
    toList
    unique
    ;

  licenseCosts = {
    free = "无许可费";
    gratisCommercialUse = "商业免费许可";
    gratisPersonalUse = "个人免费许可";
    paid = "付费使用";
  };

  noticeLevels = {
    caution = "警示";
    important = "重要";
    note = "说明";
    tip = "提示";
    warning = "警告";
  };

  styles = {
    art = "艺术字体";
    cal = "书法字体";
    fangsong = "仿宋";
    handwritten = "手写体";
    hei = "黑体";
    kai = "楷体";
    li = "隶书";
    mono = "等宽字体";
    rounded = "圆体";
    sans = "无衬线体";
    serif = "衬线体";
    song = "宋体";
    symbol = "符号字体";
    unknown = "未知";
  };

  vendors = {
    alibaba = "Alibaba Design（阿里巴巴）";
    alimama = "Alimama（阿里妈妈）";
    amorepacific = "AMOREPACIFIC（爱茉莉太平洋）";
    apple = "Apple（苹果）";
    ayaka14732 = "ayaka14732（繁媛字體）";
    babelstone = "BabelStone";
    bookk = "BOOKK（부크크）";
    buttaiwan = "ZiHi（字嗨）";
    bytedance = "ByteDance（字节跳动）";
    chenyu = "劉韋辰／王立宇（辰宇落雁體）";
    chilltype = "ChillType（寒蝉字型）";
    chiron = "Chiron Fonts（昭源字體）";
    chncwk = "chncwk／izfsk-ium（屏显臻宋）";
    chosun = "Chosun Ilbo（朝鲜日报）";
    ctex = "CTeX-org（中国 TeX 社区）";
    cubic11 = "Cubic 11 项目（ACh-K）";
    cwtex = "cwTeX Q";
    dingtalk = "DingTalk（钉钉）";
    douyu = "DouYu（斗鱼）";
    fancytype = "Fancytype（字言字型 / Luke Liu）";
    fontdasu = "FONTDASU（只野凡字）";
    foundertype = "FounderType（方正字库）";
    gyeonggi = "Gyeonggi Province（京畿道）";
    hankyoreh = "Hankyoreh（韩民族日报）";
    hanwang = "H.T.Wang Free Fonts（王漢宗自由字型）";
    hanyi = "Hanyi Fonts（汉仪字库）";
    huawei = "Huawei（华为）";
    huayuan = "Kevin Wu（桦源黑体）";
    huozicool = "Huozicool（特里活字库）";
    ichitenfont = "I.字坊／刻石錄";
    ito = "糸 FONT";
    jasonhandwriting = "游清松（清松手寫體）";
    jikasei = "自家製フォント工房";
    justfont = "justfont";
    kingnam = "荆南字坊（Kingnam Type）";
    kopus = "KOPUS（韩国出版人会议）";
    kpipa = "KPIPA（韩国出版文化产业振兴院）";
    line = "LINE";
    lingdong = "LingDong Huang（令東）";
    lxgw = "LXGW（落霞孤鹜）";
    maoken = "猫啃网开源字体（Maoken Fonts）";
    microsoft = "Microsoft（微软）";
    miiiller = "Miiiller（香萃字库）";
    naver = "NAVER";
    oppo = "OPPO";
    projectccs = "汉字研究计划（project-ccs）";
    ridi = "RIDI（리디）";
    slidefont = "演示字体（SlideFont）";
    takushun = "takushun（文津／文渊字体）";
    takwolf = "TakWolf（像素字体工房）";
    tanuki = "たぬきフォント";
    taobao = "Taobao（淘宝）";
    tianheng = "TianHeng（天珩字库）";
    trionestype = "TrionesType（璇璣造字）";
    tsangertype = "TsangerType（仓耳字库）";
    wenquanyi = "文泉驿项目（WenQuanYi）";
    xiaomi = "Xiaomi（小米）";
    yoondesign = "YoonDesign（윤디자인）";
    zcool = "ZCOOL（站酷）";
  };

  stringList =
    value: isList value && all isString value;

  ordered =
    values: values == sort lessThan (unique values);

  nonempty =
    value:
    isString value
    && match "[[:space:]]*" value == null;

  httpUrl =
    value:
    isString value
    && match "https?://[^[:space:]]+" value != null;

  validNotice =
    notice:
    isAttrs notice
    &&
      attrNames (removeAttrs notice [ "url" ]) == [
        "level"
        "text"
      ]
    && isString notice.level
    && noticeLevels ? ${notice.level}
    && nonempty notice.text
    && (!(notice ? url) || httpUrl notice.url);

  validate =
    id: info:
    assert assertMsg
      (
        isAttrs info
        &&
          attrNames (
            removeAttrs info [
              "embedding"
              "notices"
            ]
          ) == [
            "displayName"
            "languages"
            "licenseCost"
            "styles"
            "vendor"
          ]
      )
      "${id}: chinese-fonts-overlay-pages must declare displayName, languages, licenseCost, styles, and vendor; embedding and notices are optional";
    assert assertMsg
      (!(info ? embedding) || isBool info.embedding)
      "${id}: chinese-fonts-overlay-pages.embedding must be a boolean";
    assert assertMsg (nonempty info.displayName)
      "${id}: chinese-fonts-overlay-pages.displayName must be a nonempty string";
    assert assertMsg
      (
        isList (info.notices or [ ])
        && all validNotice (info.notices or [ ])
      )
      "${id}: chinese-fonts-overlay-pages.notices must be a list of level/text entries with a registered level, nonempty text, and an optional HTTP(S) url";
    assert assertMsg
      (
        isString info.licenseCost
        && licenseCosts ? ${info.licenseCost}
      )
      "${id}: chinese-fonts-overlay-pages.licenseCost must be free, gratisCommercialUse, gratisPersonalUse, or paid";
    assert assertMsg
      (isString info.vendor && vendors ? ${info.vendor})
      "${id}: chinese-fonts-overlay-pages.vendor must name a registered vendor";
    assert assertMsg
      (
        stringList info.languages
        && ordered info.languages
        && all (
          tag:
          match "[a-z]{2,3}(-[a-z0-9]{2,8})*" tag != null
        ) info.languages
      )
      "${id}: chinese-fonts-overlay-pages.languages must be a sorted, unique list of Fontconfig language tags";
    assert assertMsg
      (
        stringList info.styles
        && info.styles != [ ]
        && ordered info.styles
        && all (style: styles ? ${style}) info.styles
        && (
          info.styles == [ "unknown" ]
          || !(elem "unknown" info.styles)
        )
      )
      "${id}: chinese-fonts-overlay-pages.styles must be sorted, unique registered styles; unknown must stand alone";
    info;

  validatePackage =
    attribute: package:
    let
      meta = package.meta or { };
      licenses = toList (meta.license or [ ]);
      homepages = toList (meta.homepage or [ ]);
    in
    assert assertMsg (nonempty
      (package.pname or null)
    ) "${attribute}: pname must be a nonempty string";
    assert assertMsg
      (nonempty (package.version or null))
      "${attribute}: version must be a nonempty string";
    assert assertMsg
      (nonempty (meta.description or null))
      "${attribute}: meta.description must be a nonempty string";
    assert assertMsg
      (isString (meta.longDescription or ""))
      "${attribute}: meta.longDescription must be a string";
    assert assertMsg
      (homepages != [ ] && all httpUrl homepages)
      "${attribute}: meta.homepage must contain one or more HTTP(S) URLs";
    assert assertMsg
      (
        licenses != [ ]
        && all (
          license:
          nonempty license
          || (
            isAttrs license
            && nonempty (
              license.fullName or (license.shortName or null)
            )
            && (!(license ? free) || isBool license.free)
            && (!(license ? url) || httpUrl license.url)
          )
        ) licenses
      )
      "${attribute}: meta.license must contain named licenses with valid optional free and url fields";
    assert assertMsg
      (
        !(meta ? redistributable)
        || isBool meta.redistributable
      )
      "${attribute}: meta.redistributable must be a boolean";
    validate attribute (
      package.chinese-fonts-overlay-pages or { }
    );
in
{
  inherit
    licenseCosts
    noticeLevels
    styles
    validate
    validatePackage
    vendors
    ;
}
