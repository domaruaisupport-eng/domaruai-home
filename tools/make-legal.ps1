<#
  Makes privacy.html and terms.html from Domaru's legal texts, so the website says exactly what they say.
  The layout is Design's (DR-314): a "Last updated" line, an "In short" box, a contents list, then the sections.

  Run it again whenever a text changes:
    powershell -ExecutionPolicy Bypass -File tools\make-legal.ps1 -Repo <path to ai-native-os>

  Sources (in the app's repository):
    docs\legal\privacy-policy-draft.md  -> privacy.html
    docs\legal\terms-of-use-draft.md    -> terms.html
  The drafts' review notes (the "> ..." block at the top, the "(new)"/"(changed)" marks and everything from the
  "---" line on, "Before publishing") are left out. Square-bracket placeholders such as [contact email] are kept and
  highlighted, so none can be published by mistake.

  The script is ASCII on purpose: Windows PowerShell 5.1 reads scripts without a BOM in the system code page.
#>
param(
  [Parameter(Mandatory = $true)][string]$Repo
)
$ErrorActionPreference = 'Stop'
$site = Split-Path -Parent $PSScriptRoot

function ConvertTo-Inline([string]$s) {
  $s = $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
  # A bare Markdown link, <https://example.org/>, becomes a link showing its own address (as the app's reader does).
  $s = [regex]::Replace($s, '&lt;(https?://[^\s&]+(?:&amp;[^\s&]+)*)&gt;', '<a href="$1">$1</a>')
  $s = [regex]::Replace($s, '`([^`]+)`', '<code>$1</code>')
  $s = [regex]::Replace($s, '\*\*([^*]+)\*\*', '<b>$1</b>')
  $s = [regex]::Replace($s, '\[([^\]]+)\]', '<span class="ph">[$1]</span>')
  return $s
}

function Get-Slug([string]$h) {
  if ($h -match '^(\d+)\.') { return 's' + $Matches[1] }
  return ([regex]::Replace($h.ToLower(), '[^a-z0-9]+', '-')).Trim('-')
}

function Split-Place([string]$cell) {
  # "Hugging Face (huggingface.co, *.hf.co)" -> name + hosts: the last top-level parenthesis holds the hosts.
  $m = [regex]::Match($cell, '^(.*?)\s*\(((?:[^()]|\([^()]*\))*)\)\s*$')
  if (-not $m.Success) { return @($cell, '') }
  return @($m.Groups[1].Value, $m.Groups[2].Value)
}

function Convert-Legal([string]$source, [string]$title, [string]$page, [string]$updatedExtra) {
  $all = [IO.File]::ReadAllLines($source, [Text.Encoding]::UTF8)
  $lines = @()
  foreach ($l in $all) {
    if ($l.Trim() -eq '---') { break }               # "Before publishing" and the rest are review notes
    if ($l -match '^>') { continue }                 # the draft's review note
    $l = [regex]::Replace($l, '\s*\*\*\((new|changed)\)\*\*', '')
    $l = [regex]::Replace($l, '\*\*\((new|changed)\)\s*', '**')
    $lines += $l
  }

  $updated = ''
  $intro = New-Object System.Text.StringBuilder
  $short = New-Object System.Text.StringBuilder
  $body = New-Object System.Text.StringBuilder
  $toc = New-Object System.Text.StringBuilder
  $target = $intro
  $i = 0
  while ($i -lt $lines.Count) {
    $line = $lines[$i]
    if ($line.Trim() -eq '' -or $line -match '^# ') { $i++; continue }

    if ($line -match '^## (.+)$') {
      $h = $Matches[1].Trim()
      if ($h -eq 'In short') { $target = $short; $i++; continue }
      $id = Get-Slug $h
      [void]$toc.AppendLine("      <li><a href=`"#$id`">$(ConvertTo-Inline $h)</a></li>")
      $target = $body
      [void]$body.AppendLine("    <h2 id=`"$id`">$(ConvertTo-Inline $h)</h2>")
      $i++; continue
    }

    if ($line -match '^\| ') {
      $rows = @()
      while ($i -lt $lines.Count -and $lines[$i] -match '^\|') { $rows += $lines[$i]; $i++ }
      $cells = { param($r) ($r.Trim().Trim('|') -split ' \| ') | ForEach-Object { $_.Trim() } }
      $head = & $cells $rows[0]
      [void]$target.AppendLine('    <table>')
      [void]$target.AppendLine('      <thead><tr>' + (($head | ForEach-Object { "<th>$(ConvertTo-Inline $_)</th>" }) -join '') + '</tr></thead>')
      [void]$target.AppendLine('      <tbody>')
      foreach ($r in $rows[2..($rows.Count - 1)]) {
        $c = & $cells $r
        $place = Split-Place $c[0]
        $hosts = if ($place[1]) { "<span class=`"host`">$(ConvertTo-Inline $place[1])</span>" } else { '' }
        $tds = @("<td data-th=`"$($head[0])`">$(ConvertTo-Inline $place[0])$hosts</td>")
        for ($k = 1; $k -lt $c.Count; $k++) {
          $cls = if ($k -eq $c.Count - 1 -and $head[$k] -eq 'When') { ' class="when"' } else { '' }
          $tds += "<td data-th=`"$($head[$k])`"$cls>$(ConvertTo-Inline $c[$k])</td>"
        }
        [void]$target.AppendLine('        <tr>' + ($tds -join '') + '</tr>')
      }
      [void]$target.AppendLine('      </tbody>')
      [void]$target.AppendLine('    </table>')
      continue
    }

    if ($line -match '^- ') {
      [void]$target.AppendLine('    <ul>')
      while ($i -lt $lines.Count -and $lines[$i] -match '^- (.*)$') {
        $item = $Matches[1]; $i++
        while ($i -lt $lines.Count -and $lines[$i] -match '^  +(\S.*)$') { $item += ' ' + $Matches[1]; $i++ }
        [void]$target.AppendLine("      <li>$(ConvertTo-Inline $item)</li>")
      }
      [void]$target.AppendLine('    </ul>')
      continue
    }

    $para = $line.Trim(); $i++
    while ($i -lt $lines.Count -and $lines[$i].Trim() -ne '' -and $lines[$i] -notmatch '^(#|- |\|)') { $para += ' ' + $lines[$i].Trim(); $i++ }
    if (-not $updated -and $para -match '^Last updated ([^.]+)\.\s*(.*)$') {
      $updated = $Matches[1]; $para = $Matches[2]
      if (-not $para) { continue }
    }
    [void]$target.AppendLine("    <p>$(ConvertTo-Inline $para)</p>")
  }
  if (-not $updated) { throw "No 'Last updated' line in $source" }
  if ($short.Length -eq 0) { throw "No 'In short' section in $source" }

  # The publisher and the contact address come from the text itself, so the "Last updated" line says what it says.
  $text = $lines -join ' '
  $who = [regex]::Match($text, '(?:between you and|made by) (.+?) \("we"\)')
  $mail = [regex]::Match($text, 'reach us at\s+([^\s\[\]]+@[^\s\[\]]+?)\.?(\s|$)')
  $name = if ($who.Success) { ConvertTo-Inline $who.Groups[1].Value } else { '<span class="ph">[Publisher legal name]</span>' }
  $email = if ($mail.Success) { $mail.Groups[1].Value } else { '[contact email]' }
  $updatedExtra = $updatedExtra.Replace('{name}', $name).Replace('{email}', $email)
  $updatedLine = "Last updated $(ConvertTo-Inline $updated)$updatedExtra"

  $html = @"
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title &middot; Domaru</title>
<meta name="referrer" content="no-referrer">
<link rel="icon" href="favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="site.css">
</head>
<body>
<a class="skip" href="#main">Skip to content</a>

<!--#header-->

<main class="legal" id="main">
  <div class="wrap narrow">
    <!-- Made by tools/make-legal.ps1 from Domaru's own $($title.ToLower()) text. Change that text, not this page. -->
    <h1>$title</h1>
    <p class="updated">$updatedLine</p>
$($intro.ToString())
    <div class="short">
      <h2>In short</h2>
$($short.ToString())    </div>

    <ul class="toc" aria-label="Contents">
$($toc.ToString())    </ul>

$($body.ToString())  </div>
</main>

<!--#footer-->
</body>
</html>
"@

  # The top bar and footer come from the home page, so every page stays the same.
  $homePage = [IO.File]::ReadAllText((Join-Path $site 'index.html'), [Text.Encoding]::UTF8)
  $header = [regex]::Match($homePage, '(?s)<header class="top">.*?</header>').Value
  $footer = [regex]::Match($homePage, '(?s)<footer>.*?</footer>').Value
  if (-not $header -or -not $footer) { throw 'Could not find the top bar or the footer in index.html' }
  $header = $header.Replace('<a href="#download">', '<a href="./#download">')
  $header = $header.Replace("<a href=`"$page`">", "<a href=`"$page`" aria-current=`"page`">")
  $html = $html.Replace('<!--#header-->', $header).Replace('<!--#footer-->', $footer)

  $out = Join-Path $site $page
  [IO.File]::WriteAllText($out, $html.Replace("`r`n", "`n"), (New-Object Text.UTF8Encoding($false)))
  Write-Output "Wrote $out (last updated $updated)"
}

$legal = Join-Path $Repo 'docs\legal'
Convert-Legal (Join-Path $legal 'privacy-policy-draft.md') 'Privacy policy' 'privacy.html' ' &middot; <a href="mailto:{email}">Questions? Write to us</a>'
Convert-Legal (Join-Path $legal 'terms-of-use-draft.md') 'Terms of use' 'terms.html' ' &middot; An agreement between you and {name}'
