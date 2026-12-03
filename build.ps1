# 하위 페이지 조립 스크립트 (다국어)
# - 언어마다 공통 헤더·모바일 메뉴·푸터를 그 언어의 첫 화면에서 가져옵니다.
#     한국어: index.html        → 결과: /<주소>.html
#     영어  : en/index.html     → 결과: /en/<주소>.html
# - 본문은 한국어 src/pages/<주소>.html, 영어 src/en/pages/<주소>.html 에 씁니다.
#   맨 위 <!--meta ... --> 에 title / description / group / cta_title / cta_desc 를 적습니다.
# - 본문 안의 {{SUBNAV}} 자리에 같은 분야의 메뉴 띠, {{CTA}} 자리에 상담 안내가 들어갑니다.
# - 오른쪽 위 언어 선택 목록은 같은 페이지의 다른 언어 주소로 자동 연결됩니다.
# 새 언어를 넣을 때: $langs 에 한 줄 추가 + <언어>/index.html + src/<언어>/pages/ 를 만들면 됩니다.
# 실행:  powershell -ExecutionPolicy Bypass -File build.ps1

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8 = New-Object Text.UTF8Encoding $false
$site = 'https://iroom-admin.com'

# 번체 중국어 페이지는 간체 원본에서 자동 생성 (tools/zh-tw.mjs)
if (-not (Test-Path (Join-Path $root 'tools/node_modules/opencc-js'))) { npm ci --prefix (Join-Path $root 'tools') --silent }
node (Join-Path $root 'tools/zh-tw.mjs')
if ($LASTEXITCODE) { throw 'zh-tw conversion failed' }

# ---- 언어 설정 ----
$langs = [ordered]@{
  ko = @{
    dir = ''; label = '한국어'; btn = 'KR'; htmlLang = 'ko'; ogLocale = 'ko_KR'
    siteName = '행정사사무소 이룸';
    crumbAria = '현재 위치'; colName = '칼럼'; colRelated = '관련 업무'; colMore = '자세히 보기'; colBy = '글 주상규 행정사'; colAll = '칼럼 전체 보기'; colEmpty = '곧 첫 칼럼이 올라옵니다.'
    authorName = '주상규'; authorTitle = '행정사 (법무부 등록 출입국민원 대행기관)'; colCtaTitle = '내 상황에 맞는 답이 필요하다면'; colCtaDesc = '칼럼은 일반적인 안내입니다. 구체적인 요건과 서류는 상황에 따라 달라지니 무료상담으로 확인하세요.'
    ctaLang = '상담 언어: 한국어 · English'; home = '홈'
    telText = '010-2518-1363'; ctaButton = '온라인 무료상담 신청'
    groupNames = @{ investment = '외국인투자·외환'; animal = '동물인허가'; immigration = '출입국·비자'; healthcare = '의료·요양'; welfare = '보훈·복지'; corporate = '법인행정' }
    groupAria  = @{ investment = '외국인투자·외환 업무'; animal = '동물인허가 업무'; immigration = '출입국·비자 업무'; healthcare = '의료·요양 업무'; welfare = '보훈·복지 업무'; corporate = '법인행정 업무' }
    names = @{
      'fdi-establishment' = '외국인투자법인 설립'; 'branch-liaison' = '지점 · 연락사무소 설치'; 'investor-visa' = '투자 · 주재원 비자'
      'investment-immigration' = '투자이민'; 'foreign-exchange' = '외국환거래 신고'
      'animal-quasi-drug' = '동물용 의약외품 · 의료기기'; 'feed-manufacturing' = '사료제조업 · 성분등록'; 'animal-business' = '동물영업 허가 · 등록'; 'animal-welfare' = '동물복지인증'
      'visa-work' = '취업비자'; 'visa-marriage' = '결혼비자 · 혼인귀화'; 'visa-residence' = '거주 · 영주권'; 'visa-overseas-korean' = '재외동포 · 국적'; 'visa-violation' = '사범심사 · 행정심판'; 'visa-usa' = '미국비자'
      'medical-corporation' = '의료법인 설립'; 'medical-device' = '의료기기 · GMP'; 'kahf' = 'KAHF 인증'; 'foreign-patient' = '외국인환자유치업'; 'elderly-care' = '요양시설 · 장기요양기관'
      'national-merit' = '국가유공자 등록'; 'veterans-review' = '보훈심사 · 이의신청'; 'national-cemetery' = '국립묘지 안장'; 'disability-registration' = '장애인 등록'
      'g2b-registration' = '나라장터 등록'; 'direct-production' = '직접생산확인'; 'excellent-product' = '우수조달 · 혁신제품 · MAS'; 'venture-innobiz' = '벤처 · 이노비즈 · 메인비즈'
      'rnd-lab' = '기업부설연구소'; 'social-enterprise' = '여성 · 장애인 · 사회적기업'; 'sobujang-root' = '소부장 · 뿌리기업'; 'iso-certification' = 'ISO 인증'
    }
  }
  en = @{
    dir = 'en'; label = 'English'; btn = 'EN'; htmlLang = 'en'; ogLocale = 'en_US'
    siteName = 'IROOM Administrative Office';
    crumbAria = 'You are here'; colName = 'Insights'; colRelated = 'Related service'; colMore = 'Learn more'; colBy = 'By Sang-kyu Joo, Licensed Administrative Agent'; colAll = 'All insights'; colEmpty = 'Our first article is coming soon.'
    authorName = 'Sang-kyu Joo'; authorTitle = 'Licensed Administrative Agent (MOJ registered immigration agency)'; colCtaTitle = 'Need an answer for your own case?'; colCtaDesc = 'These articles are general guidance. Requirements and documents depend on your situation, so check with us in a free consultation.'
    ctaLang = 'Consultation languages: English · Korean'; titleSuffix = 'IROOM Korea'; home = 'Home'
    telText = '+82-10-2518-1363'; ctaButton = 'Request a Free Consultation Online'
    groupNames = @{ investment = 'Foreign Investment & FX'; animal = 'Animal Licensing'; immigration = 'Immigration & Visa'; healthcare = 'Healthcare & Care'; welfare = 'Veterans & Welfare'; corporate = 'Corporate Affairs' }
    groupAria  = @{ investment = 'Foreign investment & FX services'; animal = 'Animal licensing services'; immigration = 'Immigration & visa services'; healthcare = 'Healthcare & care services'; welfare = 'Veterans & welfare services'; corporate = 'Corporate affairs services' }
    names = @{
      'fdi-establishment' = 'Foreign-Invested Company'; 'branch-liaison' = 'Branch · Liaison Office'; 'investor-visa' = 'Investor · Intra-Company Visa'
      'investment-immigration' = 'Immigrant Investor'; 'foreign-exchange' = 'FX Reporting'
      'animal-quasi-drug' = 'Veterinary Quasi-Drugs · Devices'; 'feed-manufacturing' = 'Feed Manufacturing'; 'animal-business' = 'Animal Business Licenses'; 'animal-welfare' = 'Animal Welfare Certification'
      'visa-work' = 'Work Visas'; 'visa-marriage' = 'Marriage Visa · Naturalization'; 'visa-residence' = 'Residence · Permanent Residency'; 'visa-overseas-korean' = 'Overseas Koreans · Nationality'; 'visa-violation' = 'Violations · Appeals'; 'visa-usa' = 'U.S. Visas'
      'medical-corporation' = 'Medical Corporation'; 'medical-device' = 'Medical Devices · GMP'; 'kahf' = 'KAHF Accreditation'; 'foreign-patient' = 'Foreign Patient Attraction'; 'elderly-care' = 'Elderly Care Facilities'
      'national-merit' = 'National Merit Registration'; 'veterans-review' = 'Veterans Review · Appeals'; 'national-cemetery' = 'National Cemetery Burial'; 'disability-registration' = 'Disability Registration'
      'g2b-registration' = 'KONEPS Registration'; 'direct-production' = 'Direct Production'; 'excellent-product' = 'Excellent · Innovative · MAS'; 'venture-innobiz' = 'Venture · Inno-Biz · Main-Biz'
      'rnd-lab' = 'Corporate R&D Center'; 'social-enterprise' = 'Women · Disabled · Social Enterprises'; 'sobujang-root' = 'MPE · Root Industry'; 'iso-certification' = 'ISO Certification'
    }
  }
  zh = @{
    dir = 'zh'; label = '简体中文'; btn = 'CN'; htmlLang = 'zh-CN'; ogLocale = 'zh_CN'
    siteName = 'IROOM 行政士事务所';
    crumbAria = '当前位置'; colName = '专栏'; colRelated = '相关业务'; colMore = '查看详情'; colBy = '作者 주상규 (Sang-kyu Joo) 行政士'; colAll = '查看全部专栏'; colEmpty = '第一篇专栏即将发布。'
    authorName = '주상규 (Sang-kyu Joo)'; authorTitle = '行政士 (韩国法务部登记出入境民愿代办机构)'; colCtaTitle = '想了解适合您情况的答案？'; colCtaDesc = '专栏内容为一般性说明。具体要件和材料因个人情况而异，欢迎通过免费咨询确认。'
    ctaLang = '咨询语言：韩语 · 英语 (Korean · English)'; titleSuffix = 'IROOM 韩国行政士'; home = '首页'
    telText = '+82-10-2518-1363'; ctaButton = '在线免费咨询'
    extraHead = '  <link href="https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@600;700&display=swap" rel="stylesheet" media="print" onload="this.media=''all''" />'
    groupNames = @{ investment = '外商投资·外汇'; animal = '动物相关许可'; immigration = '出入境·签证'; healthcare = '医疗·养老'; welfare = '报勋·福利'; corporate = '企业行政' }
    groupAria  = @{ investment = '外商投资·外汇业务'; animal = '动物相关许可业务'; immigration = '出入境·签证业务'; healthcare = '医疗·养老业务'; welfare = '报勋·福利业务'; corporate = '企业行政业务' }
    names = @{
      'fdi-establishment' = '外商投资企业设立'; 'branch-liaison' = '分公司 · 代表处'; 'investor-visa' = '投资 · 驻在签证'
      'investment-immigration' = '投资移民'; 'foreign-exchange' = '外汇交易申报'
      'animal-quasi-drug' = '动物用医药外品 · 器械'; 'feed-manufacturing' = '饲料生产 · 成分登记'; 'animal-business' = '动物营业许可 · 登记'; 'animal-welfare' = '动物福利认证'
      'visa-work' = '工作签证'; 'visa-marriage' = '结婚签证 · 婚姻入籍'; 'visa-residence' = '居住 · 永住权'; 'visa-overseas-korean' = '在外同胞 · 国籍'; 'visa-violation' = '违法审查 · 行政复议'; 'visa-usa' = '美国签证'
      'medical-corporation' = '医疗法人设立'; 'medical-device' = '医疗器械 · GMP'; 'kahf' = 'KAHF认证'; 'foreign-patient' = '外国患者招揽登记'; 'elderly-care' = '养老机构 · 长期护理'
      'national-merit' = '国家有功者登记'; 'veterans-review' = '报勋审查 · 异议申请'; 'national-cemetery' = '国立墓地安葬'; 'disability-registration' = '残疾人登记'
      'g2b-registration' = '政府采购平台注册'; 'direct-production' = '直接生产确认'; 'excellent-product' = '优秀采购 · 创新产品 · MAS'; 'venture-innobiz' = '风险企业 · Inno-Biz · Main-Biz'
      'rnd-lab' = '企业附设研究所'; 'social-enterprise' = '女性 · 残疾人 · 社会企业'; 'sobujang-root' = '材料零部件装备 · 根基企业'; 'iso-certification' = 'ISO认证'
    }
  }
  'zh-tw' = @{
    dir = 'zh-tw'; label = '繁體中文'; btn = 'TW'; htmlLang = 'zh-TW'; ogLocale = 'zh_TW'
    siteName = 'IROOM 行政士事務所';
    crumbAria = '當前位置'; colName = '專欄'; colRelated = '相關業務'; colMore = '檢視詳情'; colBy = '作者 주상규 (Sang-kyu Joo) 行政士'; colAll = '檢視全部專欄'; colEmpty = '第一篇專欄即將釋出。'
    authorName = '주상규 (Sang-kyu Joo)'; authorTitle = '行政士 (韓國法務部登記出入境民願代辦機構)'; colCtaTitle = '想了解適合您情況的答案？'; colCtaDesc = '專欄內容為一般性說明。具體要件和材料因個人情況而異，歡迎通過免費諮詢確認。'
    ctaLang = '諮詢語言：韓語 · 英語 (Korean · English)'; titleSuffix = 'IROOM 韓國行政士'; home = '首頁'
    telText = '+82-10-2518-1363'; ctaButton = '線上免費諮詢'
    extraHead = '  <link href="https://fonts.googleapis.com/css2?family=Noto+Serif+TC:wght@600;700&display=swap" rel="stylesheet" media="print" onload="this.media=''all''" />'
    groupNames = @{ investment = '外商投資·外匯'; animal = '動物相關許可'; immigration = '出入境·簽證'; healthcare = '醫療·養老'; welfare = '報勳·福利'; corporate = '企業行政' }
    groupAria  = @{ investment = '外商投資·外匯業務'; animal = '動物相關許可業務'; immigration = '出入境·簽證業務'; healthcare = '醫療·養老業務'; welfare = '報勳·福利業務'; corporate = '企業行政業務' }
    names = @{
      'fdi-establishment' = '外商投資企業設立'; 'branch-liaison' = '分公司 · 代表處'; 'investor-visa' = '投資 · 駐在簽證'
      'investment-immigration' = '投資移民'; 'foreign-exchange' = '外匯交易申報'
      'animal-quasi-drug' = '動物用醫藥外品 · 器械'; 'feed-manufacturing' = '飼料生產 · 成分登記'; 'animal-business' = '動物營業許可 · 登記'; 'animal-welfare' = '動物福利認證'
      'visa-work' = '工作簽證'; 'visa-marriage' = '結婚簽證 · 婚姻入籍'; 'visa-residence' = '居住 · 永住權'; 'visa-overseas-korean' = '在外同胞 · 國籍'; 'visa-violation' = '違法審查 · 行政複議'; 'visa-usa' = '美國簽證'
      'medical-corporation' = '醫療法人設立'; 'medical-device' = '醫療器械 · GMP'; 'kahf' = 'KAHF認證'; 'foreign-patient' = '外國患者招攬登記'; 'elderly-care' = '養老機構 · 長期護理'
      'national-merit' = '國家有功者登記'; 'veterans-review' = '報勳審查 · 異議申請'; 'national-cemetery' = '國立墓地安葬'; 'disability-registration' = '殘疾人登記'
      'g2b-registration' = '政府採購平臺註冊'; 'direct-production' = '直接生產確認'; 'excellent-product' = '優秀採購 · 創新產品 · MAS'; 'venture-innobiz' = '風險企業 · Inno-Biz · Main-Biz'
      'rnd-lab' = '企業附設研究所'; 'social-enterprise' = '女性 · 殘疾人 · 社會企業'; 'sobujang-root' = '材料零部件裝備 · 根基企業'; 'iso-certification' = 'ISO認證'
    }
  }
  ja = @{
    dir = 'ja'; label = '日本語'; btn = 'JP'; htmlLang = 'ja'; ogLocale = 'ja_JP'
    siteName = 'IROOM 行政士事務所';
    crumbAria = '現在位置'; colName = 'コラム'; colRelated = '関連業務'; colMore = '詳しく見る'; colBy = '執筆 チュ・サンギュ 行政士'; colAll = 'コラム一覧'; colEmpty = '最初のコラムを準備中です。'
    authorName = 'チュ・サンギュ (주상규)'; authorTitle = '行政士 (韓国法務部登録 出入国民願代行機関)'; colCtaTitle = 'ご自身のケースについて知りたい方へ'; colCtaDesc = 'コラムは一般的なご案内です。具体的な要件や書類は状況によって異なりますので、無料相談でご確認ください。'
    ctaLang = 'ご相談言語：韓国語・英語 (Korean · English)'; titleSuffix = 'IROOM 韓国行政士'; home = 'ホーム'
    telText = '+82-10-2518-1363'; ctaButton = 'オンライン無料相談'
    extraHead = '  <link href="https://fonts.googleapis.com/css2?family=Noto+Serif+JP:wght@600;700&display=swap" rel="stylesheet" media="print" onload="this.media=''all''" />'
    groupNames = @{ investment = '外国人投資・外為'; animal = '動物関連許認可'; immigration = '出入国・ビザ'; healthcare = '医療・介護'; welfare = '報勲・福祉'; corporate = '法人行政' }
    groupAria  = @{ investment = '外国人投資・外為業務'; animal = '動物関連許認可業務'; immigration = '出入国・ビザ業務'; healthcare = '医療・介護業務'; welfare = '報勲・福祉業務'; corporate = '法人行政業務' }
    names = @{
      'fdi-establishment' = '外国人投資法人設立'; 'branch-liaison' = '支店 · 駐在員事務所'; 'investor-visa' = '投資 · 駐在ビザ'
      'investment-immigration' = '投資移民'; 'foreign-exchange' = '外国為替取引申告'
      'animal-quasi-drug' = '動物用医薬部外品 · 医療機器'; 'feed-manufacturing' = '飼料製造業 · 成分登録'; 'animal-business' = '動物営業許可 · 登録'; 'animal-welfare' = '動物福祉認証'
      'visa-work' = '就労ビザ'; 'visa-marriage' = '結婚ビザ · 婚姻帰化'; 'visa-residence' = '居住 · 永住権'; 'visa-overseas-korean' = '在外同胞 · 国籍'; 'visa-violation' = '違反審査 · 行政審判'; 'visa-usa' = '米国ビザ'
      'medical-corporation' = '医療法人設立'; 'medical-device' = '医療機器 · GMP'; 'kahf' = 'KAHF認証'; 'foreign-patient' = '外国人患者誘致業登録'; 'elderly-care' = '介護施設 · 長期療養機関'
      'national-merit' = '国家有功者登録'; 'veterans-review' = '報勲審査 · 異議申立て'; 'national-cemetery' = '国立墓地への安葬'; 'disability-registration' = '障害者登録'
      'g2b-registration' = '電子調達システム登録'; 'direct-production' = '直接生産確認'; 'excellent-product' = '優秀調達 · 革新製品 · MAS'; 'venture-innobiz' = 'ベンチャー · Inno-Biz · Main-Biz'
      'rnd-lab' = '企業付設研究所'; 'social-enterprise' = '女性 · 障害者 · 社会的企業'; 'sobujang-root' = '素材部品装備 · 基盤産業企業'; 'iso-certification' = 'ISO認証'
    }
  }
}

# 분야별 메뉴 띠 순서 (주소)
$groups = [ordered]@{
  investment  = @{ label = 'INVESTMENT'; items = @('fdi-establishment','branch-liaison','investor-visa','investment-immigration','foreign-exchange') }
  animal      = @{ label = 'ANIMAL'; items = @('animal-quasi-drug','feed-manufacturing','animal-business','animal-welfare') }
  immigration = @{ label = 'VISA'; items = @('visa-work','visa-marriage','visa-residence','visa-overseas-korean','visa-violation','visa-usa') }
  healthcare  = @{ label = 'HEALTHCARE'; items = @('medical-corporation','medical-device','kahf','foreign-patient','elderly-care') }
  welfare     = @{ label = 'WELFARE'; items = @('national-merit','veterans-review','national-cemetery','disability-registration') }
  corporate   = @{ label = 'CORPORATE'; items = @('g2b-registration','direct-production','excellent-product','venture-innobiz','rnd-lab','social-enterprise','sobujang-root','iso-certification') }
}

function Get-Prefix($code) { $d = $langs[$code].dir; if ($d) { "/$d" } else { '' } }
# 주소 경로: 'column/index' 는 '/column/' 로
function Get-PagePath($code, $slug) { "$(Get-Prefix $code)/$($slug -replace '(^|/)index$','$1')" }
function Get-PageUrl($code, $slug) { "$site$(Get-PagePath $code $slug)" }
function Get-SrcDir($code) {
  if ($code -eq 'ko') { Join-Path $root 'src/pages' } else { Join-Path $root "src/$code/pages" }
}
function Test-PageExists($code, $slug) {
  if (-not $slug) { return $true }
  Test-Path (Join-Path (Get-SrcDir $code) "$slug.html")
}

# 언어 선택 목록: 같은 페이지의 다른 언어 주소로 연결 (그 언어 페이지가 없으면 그 언어 첫 화면)
function Set-LangSwitch([string]$html, [string]$cur, [string]$slug) {
  $items = @(foreach ($code in $langs.Keys) {
    $p = Get-Prefix $code
    $href = $(if ($slug -and (Test-PageExists $code $slug)) { Get-PagePath $code $slug } elseif ($slug -like 'column/*' -and (Test-PageExists $code 'column/index')) { "$p/column/" } else { "$p/" })
    $currentAttr = $(if ($code -eq $cur) { ' aria-current="true"' } else { '' })
    "            <li><a href=`"$href`" lang=`"$($langs[$code].htmlLang)`" hreflang=`"$($langs[$code].htmlLang)`"$currentAttr>$($langs[$code].label)</a></li>"
  })
  $list = "<ul class=`"lang__list`">`n" + ($items -join "`n") + "`n          </ul>"
  $html = [regex]::Replace($html, '(?s)<ul class="lang__list">.*?</ul>', { param($m) $list })
  $html = [regex]::Replace($html, '(?s)(<button class="lang__btn"[^>]*>\s*<svg.*?</svg>\s*)\w+(\s*</button>)', { param($m) $m.Groups[1].Value + $langs[$cur].btn + $m.Groups[2].Value })
  return $html
}

# 원본 맨 위 <!--meta ... --> 읽기
function Read-Meta([string]$src) {
  $m = [regex]::Match($src, '(?s)^\s*<!--meta(.*?)-->')
  $meta = @{}
  foreach ($line in ($m.Groups[1].Value -split "`n")) {
    if ($line -match '^\s*(\w+)\s*:\s*(.+?)\s*$') { $meta[$Matches[1]] = $Matches[2] }
  }
  @{ meta = $meta; body = $src.Substring($m.Length).Trim("`r", "`n") }
}

# x-default: 해당 언어가 없는 방문자에게 보여줄 페이지 (영어 우선, 없으면 한국어)
function Get-DefaultCode([string]$slug) { $(if (Test-PageExists 'en' $slug) { 'en' } else { 'ko' }) }

# hreflang: 이 페이지가 있는 언어들 + x-default
function Get-Alternates([string]$slug) {
  $lines = @(foreach ($code in $langs.Keys) {
    if (Test-PageExists $code $slug) { "  <link rel=`"alternate`" hreflang=`"$($langs[$code].htmlLang)`" href=`"$(Get-PageUrl $code $slug)`" />" }
  })
  $lines += "  <link rel=`"alternate`" hreflang=`"x-default`" href=`"$(Get-PageUrl (Get-DefaultCode $slug) $slug)`" />"
  return ($lines -join "`n")
}

# 마지막 수정일: 원본 파일의 마지막 커밋 날짜 (커밋 전이면 오늘)
function Get-LastMod([string]$file) {
  $d = (git -C $root log -1 --format=%cs -- $file 2>$null)
  $changed = (git -C $root status --porcelain -- $file 2>$null)
  if (-not $d -or $changed) { (Get-Date).ToString('yyyy-MM-dd') } else { $d }
}

$sitemapUrls = @()
$sitemapInfo = @{}   # url -> @{ code; slug; lastmod }

foreach ($code in $langs.Keys) {
  $L = $langs[$code]
  $prefix = Get-Prefix $code
  $outDir = $(if ($L.dir) { Join-Path $root $L.dir } else { $root })
  $shellFile = Join-Path $outDir 'index.html'
  if (-not (Test-Path $shellFile)) { Write-Host "skip $code (no index.html)"; continue }

  # 첫 화면의 언어 목록도 최신으로 맞춤
  $index = [IO.File]::ReadAllText($shellFile, [Text.Encoding]::UTF8)
  $index = Set-LangSwitch $index $code ''
  [IO.File]::WriteAllText($shellFile, $index, $utf8)
  $sitemapUrls += (Get-PageUrl $code '')
  $sitemapInfo[(Get-PageUrl $code '')] = @{ code = $code; slug = ''; lastmod = (Get-LastMod $shellFile) }

  $shellStart = $index.IndexOf('  <!-- 이룸 마크')
  $mainStart  = $index.IndexOf('  <main>')
  $mainEnd    = $index.IndexOf('  </main>') + '  </main>'.Length
  $headerPart = $index.Substring($shellStart, $mainStart - $shellStart)
  $footerPart = $index.Substring($mainEnd)

  $srcDir = Get-SrcDir $code
  if (-not (Test-Path $srcDir)) { continue }

  # 칼럼 글 목록 (최신순) — 칼럼 첫 화면의 {{COLUMN_LIST}} 에 들어감
  $colDir = Join-Path $srcDir 'column'
  $columns = @()
  if (Test-Path $colDir) {
    $columns = @(Get-ChildItem $colDir -Filter *.html | Where-Object { $_.BaseName -ne 'index' } | ForEach-Object {
      $cm = Read-Meta ([IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8))
      [pscustomobject]@{ slug = $_.BaseName; title = $cm.meta.title; description = $cm.meta.description; date = $cm.meta.date; topic = $cm.meta.topic }
    } | Sort-Object date -Descending)
  }

  Get-ChildItem $srcDir -Filter *.html -Recurse | ForEach-Object {
    $slug = $_.FullName.Substring($srcDir.Length + 1).Replace('\','/') -replace '\.html$',''
    $src  = [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8)
    $parsed = Read-Meta $src
    $meta = $parsed.meta
    $body = $parsed.body
    $isArticle = ($slug -like 'column/*' -and $slug -ne 'column/index')

    # 칼럼 글: 본문을 글 틀로 감쌈
    if ($isArticle) {
      $topicLink = ''
      if ($meta.topic -and $L.names[$meta.topic]) {
        $topicLink = @"
          <aside class="article__related">
            <a href="$prefix/$($meta.topic)"><small>$($L.colRelated)</small><strong>$($L.names[$meta.topic].Replace('&','&amp;'))</strong><em>$($L.colMore)</em></a>
          </aside>
"@
      }
      $body = @"
  <main>
    <section class="sub-hero sub-hero--article" id="top">
      <svg class="sub-hero__mark" viewBox="0 0 64 64" aria-hidden="true"><use href="#iroom-mark"/></svg>
      <div class="container">
        <ol class="crumb" aria-label="$($L.crumbAria)">
          <li><a href="$prefix/">$($L.home)</a></li>
          <li><a href="$prefix/column/">$($L.colName)</a></li>
          <li aria-current="page">$($meta.title)</li>
        </ol>
        <p class="eyebrow eyebrow--light reveal">COLUMN · <time datetime="$($meta.date)">$($meta.date)</time></p>
        <h1 class="sub-hero__title sub-hero__title--article reveal">$($meta.title)</h1>
        <p class="sub-hero__lead reveal">$($meta.description)</p>
      </div>
    </section>

    <div class="doc doc--article">
      <div class="container">
        <article class="article">
          <p class="article__byline">$($L.colBy) · <time datetime="$($meta.date)">$($meta.date)</time></p>
          <div class="article__body prose">
$body
          </div>
$topicLink
          <p class="article__back"><a href="$prefix/column/">← $($L.colAll)</a></p>
        </article>
      </div>
    </div>

    {{CTA}}
  </main>
"@
    }

    # 칼럼 첫 화면: 글 목록
    if ($body.Contains('{{COLUMN_LIST}}')) {
      $cards = ($columns | ForEach-Object {
        $tag = $(if ($_.topic -and $L.names[$_.topic]) { $L.names[$_.topic].Replace('&','&amp;') } else { 'COLUMN' })
        "          <a href=`"$prefix/column/$($_.slug)`" class=`"reveal`"><small>$($_.date) · $tag</small><strong>$($_.title)</strong><p>$($_.description)</p><em>$($L.colMore)</em></a>"
      }) -join "`n"
      if (-not $cards) { $cards = "          <p class=`"note`">$($L.colEmpty)</p>" }
      $body = $body.Replace('{{COLUMN_LIST}}', $cards)
    }

    $g = $(if ($meta.group) { $groups[$meta.group] } else { $null })
    if ($g) {
      $lis = ($g.items | ForEach-Object {
        $cur = $(if ($_ -eq $slug) { ' aria-current="page"' } else { '' })
        "          <li><a href=`"$prefix/$_`"$cur>$($L.names[$_].Replace('&','&amp;'))</a></li>"
      }) -join "`n"
      $subnav = @"
    <nav class="subnav" aria-label="$($L.groupAria[$meta.group].Replace('&','&amp;'))">
      <div class="container">
        <ul>
          <li class="subnav__label">$($g.label)</li>
$lis
        </ul>
      </div>
    </nav>
"@
      $body = $body.Replace('    {{SUBNAV}}', $subnav)
    }

    if ($body.Contains('{{CTA}}')) {
      if (-not $meta.cta_title) { $meta.cta_title = $L.colCtaTitle; $meta.cta_desc = $L.colCtaDesc }
      $cta = @"
    <!-- ============ CONTACT CTA ============ -->
    <section class="cta" id="contact">
      <div class="container cta__inner">
        <div class="cta__text">
          <p class="eyebrow eyebrow--light">FREE CONSULTATION</p>
          <h2 class="cta__title reveal">$($meta.cta_title)</h2>
          <p class="cta__desc reveal">$($meta.cta_desc)</p>
        </div>
        <div class="cta__box reveal">
          <a href="tel:+821025181363" class="cta__tel"><span>TEL</span><strong>$($L.telText)</strong></a>
          <div class="messengers">
            <a href="http://qr.kakao.com/talk/NhVM56Fj9Mb7Wl0XL_kRTVU6MC4-" class="msg msg--kakao" data-qr="/assets/qr/kakaotalk.png" target="_blank" rel="noopener">KakaoTalk</a>
            <a href="/assets/qr/wechat.png" class="msg msg--wechat" data-qr="/assets/qr/wechat.png" target="_blank" rel="noopener">WeChat</a>
            <a href="https://wa.me/qr/JP6YUZPFEYEHB1" class="msg msg--whatsapp" data-qr="/assets/qr/whatsapp.png" target="_blank" rel="noopener">WhatsApp</a>
            <a href="https://line.me/ti/p/SnYjJqZVzE" class="msg msg--line" data-qr="/assets/qr/line.png" target="_blank" rel="noopener">LINE</a>
          </div>
          <p class="cta__lang">$($L.ctaLang)</p>
          <a href="mailto:joosk1363@gmail.com" class="btn btn--gold btn--block" data-consult>$($L.ctaButton) <span aria-hidden="true">→</span></a>
        </div>
      </div>
    </section>
"@
      $body = $body.Replace('    {{CTA}}', $cta)
    }

    # ---- 검색엔진 · 공유용 정보 ----
    $url = Get-PageUrl $code $slug
    $suffix = $(if ($L.titleSuffix) { $L.titleSuffix } else { $L.siteName })
    $fullTitle = "$($meta.title) | $suffix"
    $robots = $(if ($meta.robots) { $meta.robots } else { 'index, follow' })
    $crumbs = @(@{ n = $L.home; u = (Get-PageUrl $code '') })
    if ($meta.group -and $L.groupNames[$meta.group]) { $crumbs += @{ n = $L.groupNames[$meta.group]; u = "$site$prefix/#$($meta.group)" } }
    if ($isArticle) { $crumbs += @{ n = $L.colName; u = (Get-PageUrl $code 'column/index') } }
    $crumbs += @{ n = $meta.title; u = $url }
    $pos = 0
    $crumbJson = ($crumbs | ForEach-Object { $pos++; "{`"@type`":`"ListItem`",`"position`":$pos,`"name`":`"$(($_.n -replace '&amp;','&') -replace '"','\"')`",`"item`":`"$($_.u)`"}" }) -join ','
    $alternates = $(if ($slug -ne '404') { Get-Alternates $slug } else { '' })
    # 업무 페이지: 이 페이지가 설명하는 서비스와 제공 사무소 (검색엔진용)
    $jsonStr = { param($s) (($s -replace '<br\s*/?>',' ' -replace '&amp;','&' -replace '&quot;','"') -replace '\\','\\' -replace '"','\"') }
    $serviceLd = ''
    if ($meta.group) {
      $svcName = & $jsonStr $L.names[$slug]
      $serviceLd = "`n  <script type=`"application/ld+json`">{`"@context`":`"https://schema.org`",`"@type`":`"Service`",`"name`":`"$(& $jsonStr $meta.title)`",`"serviceType`":`"$svcName`",`"description`":`"$(& $jsonStr $meta.description)`",`"url`":`"$url`",`"inLanguage`":`"$($L.htmlLang)`",`"areaServed`":{`"@type`":`"Country`",`"name`":`"South Korea`"},`"provider`":{`"@type`":`"LegalService`",`"@id`":`"$site/#office`",`"name`":`"$(& $jsonStr $L.siteName)`",`"url`":`"$(Get-PageUrl $code '')`",`"telephone`":`"+82-10-2518-1363`",`"address`":{`"@type`":`"PostalAddress`",`"streetAddress`":`"Room 311, Dongan Plaza Bldg., 175 Simin-daero`",`"addressLocality`":`"Dongan-gu, Anyang-si`",`"addressRegion`":`"Gyeonggi-do`",`"postalCode`":`"14048`",`"addressCountry`":`"KR`"}}}</script>"
    }
    if ($isArticle) {
      $serviceLd = "`n  <script type=`"application/ld+json`">{`"@context`":`"https://schema.org`",`"@type`":`"Article`",`"headline`":`"$(& $jsonStr $meta.title)`",`"description`":`"$(& $jsonStr $meta.description)`",`"inLanguage`":`"$($L.htmlLang)`",`"datePublished`":`"$($meta.date)`",`"dateModified`":`"$(Get-LastMod $_.FullName)`",`"mainEntityOfPage`":`"$url`",`"image`":`"$site/assets/og-image.png`",`"author`":{`"@type`":`"Person`",`"name`":`"$(& $jsonStr $L.authorName)`",`"jobTitle`":`"$(& $jsonStr $L.authorTitle)`",`"url`":`"$(Get-PageUrl $code 'introduction')`"},`"publisher`":{`"@type`":`"Organization`",`"@id`":`"$site/#office`",`"name`":`"$(& $jsonStr $L.siteName)`",`"logo`":{`"@type`":`"ImageObject`",`"url`":`"$site/assets/icon-512.png`"}}}</script>"
    }
    $ogType = $(if ($isArticle) { 'article' } else { 'website' })
    $seo = @"
  <meta name="robots" content="$robots" />
  <link rel="canonical" href="$url" />
$alternates
  <meta property="og:type" content="$ogType" />
  <meta property="og:site_name" content="$($L.siteName)" />
  <meta property="og:locale" content="$($L.ogLocale)" />
  <meta property="og:title" content="$fullTitle" />
  <meta property="og:description" content="$($meta.description)" />
  <meta property="og:url" content="$url" />
  <meta property="og:image" content="$site/assets/og-image.png" />
  <meta property="og:image:width" content="1200" />
  <meta property="og:image:height" content="630" />
  <meta name="twitter:card" content="summary_large_image" />
  <meta name="twitter:title" content="$fullTitle" />
  <meta name="twitter:description" content="$($meta.description)" />
  <meta name="twitter:image" content="$site/assets/og-image.png" />
  <link rel="icon" type="image/png" sizes="48x48" href="/assets/favicon-48.png" />
  <link rel="apple-touch-icon" href="/assets/apple-touch-icon.png" />
  <link rel="manifest" href="/site.webmanifest" />
  <meta name="theme-color" content="#09111e" />
  <script type="application/ld+json">{"@context":"https://schema.org","@type":"BreadcrumbList","itemListElement":[$crumbJson]}</script>$serviceLd
"@
    if ($slug -ne '404') {
      $sitemapUrls += $url
      $sitemapInfo[$url] = @{ code = $code; slug = $slug; lastmod = (Get-LastMod $_.FullName) }
    }

    $head = @"
<!DOCTYPE html>
<html lang="$($L.htmlLang)">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <script src="/js/analytics.js"></script>
  <title>$fullTitle</title>
  <meta name="description" content="$($meta.description)" />
$seo
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@500;600&family=Noto+Serif+KR:wght@500;700&display=swap" rel="stylesheet" />
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css" />
$($L.extraHead)
  <link rel="icon" type="image/svg+xml" href="/assets/favicon.svg" />
  <link rel="stylesheet" href="/css/style.css" />
  <link rel="stylesheet" href="/css/sub.css" />
</head>
<body class="is-sub">

"@
    $header = Set-LangSwitch $headerPart $code $slug
    $page = $head + $header + $body + "`n" + $footerPart
    $outFile = Join-Path $outDir "$slug.html"
    New-Item -ItemType Directory -Force (Split-Path $outFile) | Out-Null
    [IO.File]::WriteAllText($outFile, $page, $utf8)
    Write-Host "built $($L.dir)/$slug.html"
  }
}

# ---- 사이트맵 (sitemap.xml) ----
# 각 주소마다 다른 언어 주소(hreflang)를 함께 적어 구글이 언어별 페이지를 묶어 이해하도록 함
$entries = $sitemapUrls | Sort-Object -Unique | ForEach-Object {
  $info = $sitemapInfo[$_]
  $isHome = $_ -match '/$'
  $freq = $(if ($isHome) { 'weekly' } else { 'monthly' })
  $prio = $(if ($isHome) { '1.0' } else { '0.8' })
  $alts = @(foreach ($c in $langs.Keys) {
    if (Test-PageExists $c $info.slug) { "    <xhtml:link rel=`"alternate`" hreflang=`"$($langs[$c].htmlLang)`" href=`"$(Get-PageUrl $c $info.slug)`" />" }
  })
  $alts += "    <xhtml:link rel=`"alternate`" hreflang=`"x-default`" href=`"$(Get-PageUrl (Get-DefaultCode $info.slug) $info.slug)`" />"
  "  <url>`n    <loc>$_</loc>`n" + ($alts -join "`n") + "`n    <lastmod>$($info.lastmod)</lastmod><changefreq>$freq</changefreq><priority>$prio</priority>`n  </url>"
}
$xml = "<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<urlset xmlns=`"http://www.sitemaps.org/schemas/sitemap/0.9`" xmlns:xhtml=`"http://www.w3.org/1999/xhtml`">`n" + ($entries -join "`n") + "`n</urlset>`n"
[IO.File]::WriteAllText((Join-Path $root 'sitemap.xml'), $xml, $utf8)
Write-Host "built sitemap.xml ($(@($entries).Count) urls)"
