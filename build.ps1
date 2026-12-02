# 하위 페이지 조립 스크립트
# - 공통 헤더·모바일 메뉴·푸터는 index.html 에서 그대로 가져옵니다 (메뉴는 index.html 한 곳만 고치면 됨).
# - 본문은 src/pages/<주소>.html 에 씁니다. 맨 위 <!--meta ... --> 에 title / description / group 을 적습니다.
# - 본문 안의 {{SUBNAV}} 자리에 같은 분야의 메뉴 띠가 들어갑니다.
# 실행:  powershell -ExecutionPolicy Bypass -File build.ps1

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8 = New-Object Text.UTF8Encoding $false

# 분야별 메뉴 띠 (주소 | 이름)
$groups = @{
  investment = @{ label = 'INVESTMENT'; aria = '외국인투자·외환 업무'; items = @(
    'fdi-establishment|외국인투자법인 설립',
    'branch-liaison|지점 · 연락사무소 설치',
    'investor-visa|투자 · 주재원 비자',
    'investment-immigration|투자이민',
    'foreign-exchange|외국환거래 신고'
  ) }
  animal = @{ label = 'ANIMAL'; aria = '동물인허가 업무'; items = @(
    'animal-quasi-drug|동물용 의약외품 · 의료기기',
    'feed-manufacturing|사료제조업 · 성분등록',
    'animal-business|동물영업 허가 · 등록',
    'animal-welfare|동물복지인증'
  ) }
  immigration = @{ label = 'VISA'; aria = '출입국·비자 업무'; items = @(
    'visa-work|취업비자',
    'visa-marriage|결혼비자 · 혼인귀화',
    'visa-residence|거주 · 영주권',
    'visa-overseas-korean|재외동포 · 국적',
    'visa-violation|사범심사 · 행정심판',
    'visa-usa|미국비자'
  ) }
  healthcare = @{ label = 'HEALTHCARE'; aria = '의료·요양 업무'; items = @(
    'medical-corporation|의료법인 설립',
    'medical-device|의료기기 · GMP',
    'kahf|KAHF 인증',
    'foreign-patient|외국인환자유치업',
    'elderly-care|요양시설 · 장기요양기관'
  ) }
  welfare = @{ label = 'WELFARE'; aria = '보훈·복지 업무'; items = @(
    'national-merit|국가유공자 등록',
    'veterans-review|보훈심사 · 이의신청',
    'national-cemetery|국립묘지 안장',
    'disability-registration|장애인 등록'
  ) }
  corporate = @{ label = 'CORPORATE'; aria = '법인행정 업무'; items = @(
    'g2b-registration|나라장터 등록',
    'direct-production|직접생산확인',
    'excellent-product|우수조달 · 혁신제품 · MAS',
    'venture-innobiz|벤처 · 이노비즈 · 메인비즈',
    'rnd-lab|기업부설연구소',
    'social-enterprise|여성 · 장애인 · 사회적기업',
    'sobujang-root|소부장 · 뿌리기업',
    'iso-certification|ISO 인증'
  ) }
}

$site = 'https://iroom-admin.com'
$sitemapUrls = @()
$groupNames = @{
  investment = '외국인투자·외환'; animal = '동물인허가'; immigration = '출입국·비자'
  healthcare = '의료·요양'; welfare = '보훈·복지'; corporate = '법인행정'
}

$index = [IO.File]::ReadAllText((Join-Path $root 'index.html'), [Text.Encoding]::UTF8)
$shellStart = $index.IndexOf('  <!-- 이룸 마크')
$mainStart  = $index.IndexOf('  <main>')
$mainEnd    = $index.IndexOf('  </main>') + '  </main>'.Length
$headerPart = $index.Substring($shellStart, $mainStart - $shellStart)
$footerPart = $index.Substring($mainEnd)

Get-ChildItem (Join-Path $root 'src/pages') -Filter *.html | ForEach-Object {
  $slug = $_.BaseName
  $src  = [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8)
  $m = [regex]::Match($src, '(?s)^\s*<!--meta(.*?)-->')
  $meta = @{}
  foreach ($line in ($m.Groups[1].Value -split "`n")) {
    if ($line -match '^\s*(\w+)\s*:\s*(.+?)\s*$') { $meta[$Matches[1]] = $Matches[2] }
  }
  $body = $src.Substring($m.Length).Trim("`r", "`n")

  $g = $(if ($meta.group) { $groups[$meta.group] } else { $null })
  if ($g) {
    $lis = ($g.items | ForEach-Object {
      $p = $_ -split '\|'
      $cur = $(if ($p[0] -eq $slug) { ' aria-current="page"' } else { '' })
      "          <li><a href=`"/$($p[0])`"$cur>$($p[1])</a></li>"
    }) -join "`n"
    $subnav = @"
    <nav class="subnav" aria-label="$($g.aria)">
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
          <a href="tel:+821025181363" class="cta__tel"><span>TEL</span><strong>010-2518-1363</strong></a>
          <div class="messengers">
            <a href="#" class="msg msg--kakao">KakaoTalk</a>
            <a href="#" class="msg msg--wechat">WeChat</a>
            <a href="#" class="msg msg--whatsapp">WhatsApp</a>
            <a href="#" class="msg msg--line">LINE</a>
          </div>
          <a href="mailto:joosk1363@gmail.com" class="btn btn--gold btn--block">온라인 무료상담 신청 <span aria-hidden="true">→</span></a>
        </div>
      </div>
    </section>
"@
    $body = $body.Replace('    {{CTA}}', $cta)
  }

  # ---- 검색엔진 · 공유용 정보 ----
  $url = "$site/$slug"
  $fullTitle = "$($meta.title) | 행정사사무소 이룸"
  $robots = $(if ($meta.robots) { $meta.robots } else { 'index, follow' })
  $crumbs = @(@{ n = '홈'; u = "$site/" })
  if ($meta.group -and $groupNames[$meta.group]) { $crumbs += @{ n = $groupNames[$meta.group]; u = "$site/#$($meta.group)" } }
  $crumbs += @{ n = $meta.title; u = $url }
  $pos = 0
  $crumbJson = ($crumbs | ForEach-Object { $pos++; "{`"@type`":`"ListItem`",`"position`":$pos,`"name`":`"$($_.n)`",`"item`":`"$($_.u)`"}" }) -join ','
  $seo = @"
  <meta name="robots" content="$robots" />
  <link rel="canonical" href="$url" />
  <meta property="og:type" content="website" />
  <meta property="og:site_name" content="행정사사무소 이룸" />
  <meta property="og:locale" content="ko_KR" />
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
  <script type="application/ld+json">{"@context":"https://schema.org","@type":"BreadcrumbList","itemListElement":[$crumbJson]}</script>
"@
  if ($slug -ne '404') { $sitemapUrls += $url }

  $head = @"
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>$fullTitle</title>
  <meta name="description" content="$($meta.description)" />
$seo
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@500;600&family=Noto+Serif+KR:wght@500;700&display=swap" rel="stylesheet" />
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css" />
  <link rel="icon" type="image/svg+xml" href="/assets/favicon.svg" />
  <link rel="stylesheet" href="/css/style.css" />
  <link rel="stylesheet" href="/css/sub.css" />
</head>
<body class="is-sub">

"@
  $page = $head + $headerPart + $body + "`n" + $footerPart
  [IO.File]::WriteAllText((Join-Path $root "$slug.html"), $page, $utf8)
  Write-Host "built $slug.html"
}

# ---- 사이트맵 (sitemap.xml) ----
$today = (Get-Date).ToString('yyyy-MM-dd')
$entries = @("  <url><loc>$site/</loc><lastmod>$today</lastmod><changefreq>weekly</changefreq><priority>1.0</priority></url>")
$entries += ($sitemapUrls | Sort-Object | ForEach-Object { "  <url><loc>$_</loc><lastmod>$today</lastmod><changefreq>monthly</changefreq><priority>0.8</priority></url>" })
$xml = "<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<urlset xmlns=`"http://www.sitemaps.org/schemas/sitemap/0.9`">`n" + ($entries -join "`n") + "`n</urlset>`n"
[IO.File]::WriteAllText((Join-Path $root 'sitemap.xml'), $xml, $utf8)
Write-Host "built sitemap.xml ($($entries.Count) urls)"
