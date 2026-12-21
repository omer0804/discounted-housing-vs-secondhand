# true_discount_check.ps1
# Reproduces the "true discount" check (docs/true_discount_check_2026-12-15.md, issue #2):
# deals on the same parcels as the mechir_lamishtaken tenders, split into cheap sales (winners) and
# expensive sales (market) by their price relative to the lottery-site price, then
# discount = 1 - median(winners) / median(market), within the same tender and deal year.
#
# The split uses the price ratio itself, so it is an exploratory estimate, not an independent
# measurement: the script reports every threshold pair, three ways to handle deals that match
# more than one tender, and a histogram of the ratio (a clear valley between the groups would
# support the split; a smooth distribution would mean the thresholds create the gap).
#
# Inputs (data/raw, data/clean): part-1..3.csv (nadlan deals, ~210 MB, not in git: download from
# odata.org.il, dataset nadlan), rmi_tender_parcels_2026-12-15.csv, discounted_projects_clean.csv.
# Outputs: docs/true_discount_grid_2026-12-16.csv, docs/true_discount_ratio_histogram_2026-12-16.csv
# Run: powershell -NoProfile -File analysis\true_discount_check.ps1   (takes a few minutes)

param([string]$Root = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName Microsoft.VisualBasic
$inv = [Globalization.CultureInfo]::InvariantCulture

# ---------- 1. tenders: base price per sqm (site price + 17% VAT) and first lottery year ----------
$tenders = @{}
Import-Csv "$Root\data\clean\discounted_projects_clean.csv" -Encoding UTF8 |
  Where-Object { $_.program -eq 'mechir_lamishtaken' -and $_.rmi_tender -and [double]$_.price_per_sqm_site -gt 0 } |
  Group-Object rmi_tender | ForEach-Object {
    $tenders[$_.Name] = [pscustomobject]@{
      base  = ($_.Group | Measure-Object -Property price_per_sqm_site -Average).Average * 1.17
      year0 = ($_.Group | ForEach-Object { [int]$_.lottery_year } | Measure-Object -Minimum).Minimum
    }
  }

# ---------- 2. parcels (gush-helka) -> tenders ----------
$parcelTenders = @{}
Import-Csv "$Root\data\raw\rmi_tender_parcels_2026-12-15.csv" -Encoding UTF8 | ForEach-Object {
  if (-not $tenders.ContainsKey($_.rmi_tender)) { return }
  $g = 0; $h = 0
  if (-not [int]::TryParse($_.gush, [ref]$g) -or -not [int]::TryParse($_.helka, [ref]$h)) { return }
  $k = "$g-$h"
  if (-not $parcelTenders.ContainsKey($k)) { $parcelTenders[$k] = New-Object System.Collections.Generic.HashSet[string] }
  [void]$parcelTenders[$k].Add($_.rmi_tender)
}

# ---------- 3. deals on those parcels (dedupe by keyvalue; area 25-300 sqm; 2,000-80,000 NIS per sqm) ----------
$seen = New-Object System.Collections.Generic.HashSet[string]
$deals = New-Object System.Collections.ArrayList
$raw = 0
foreach ($part in 1..3) {
  $p = New-Object Microsoft.VisualBasic.FileIO.TextFieldParser("$Root\data\raw\part-$part.csv", [Text.Encoding]::UTF8)
  $p.SetDelimiters(','); $p.HasFieldsEnclosedInQuotes = $true
  $hdr = $p.ReadFields(); $ix = @{}; for ($i = 0; $i -lt $hdr.Count; $i++) { $ix[$hdr[$i]] = $i }
  while (-not $p.EndOfData) {
    $f = $p.ReadFields()
    $poly = $f[$ix['polygon_id']]
    if (-not $poly -or -not $parcelTenders.ContainsKey($poly)) { continue }
    if (-not $seen.Add($f[$ix['keyvalue']])) { continue }
    $raw++
    $area = 0.0; $amount = 0.0
    if (-not [double]::TryParse($f[$ix['dealnature']], [Globalization.NumberStyles]::Float, $inv, [ref]$area)) { continue }
    if (-not [double]::TryParse(($f[$ix['dealamount']] -replace ',', ''), [Globalization.NumberStyles]::Float, $inv, [ref]$amount)) { continue }
    if ($area -lt 25 -or $area -gt 300) { continue }
    $ppsqm = $amount / $area
    if ($ppsqm -lt 2000 -or $ppsqm -gt 80000) { continue }
    $year = [int]($f[$ix['dealdate']].Substring(6, 4))
    [void]$deals.Add([pscustomobject]@{ key = $f[$ix['keyvalue']]; poly = $poly; year = $year; ppsqm = $ppsqm; tenders = @($parcelTenders[$poly] | Sort-Object) })
  }
  $p.Close()
}
Write-Host "deals on tender parcels: $raw after dedupe, $($deals.Count) with plausible area and price"
$ambiguous = @($deals | Where-Object { $_.tenders.Count -gt 1 }).Count
Write-Host "deals matching more than one tender: $ambiguous"

# ---------- 4. deal-tender pairs under three ways to handle ambiguous deals ----------
function Get-Pairs($mode) {
  foreach ($d in $deals) {
    if ($mode -eq 'drop_ambiguous' -and $d.tenders.Count -gt 1) { continue }
    $list = if ($mode -eq 'first_tender') { @($d.tenders[0]) } else { $d.tenders }
    foreach ($t in $list) {
      $tt = $tenders[$t]
      [pscustomobject]@{ tender = $t; year = $d.year; lag = $d.year - $tt.year0; ppsqm = $d.ppsqm; ratio = $d.ppsqm / $tt.base }
    }
  }
}
function Median($xs) { $s = @($xs | Sort-Object); $n = $s.Count; if ($n -eq 0) { return $null }; if ($n % 2) { $s[($n - 1) / 2] } else { ($s[$n / 2 - 1] + $s[$n / 2]) / 2 } }

# ---------- 5. grid: thresholds x year window x ambiguity handling ----------
$grid = New-Object System.Collections.ArrayList
$modes = 'first_tender', 'drop_ambiguous', 'all_matches'
$pairsByMode = @{}; foreach ($m in $modes) { $pairsByMode[$m] = @(Get-Pairs $m) }
$thresholds = @(@(1.20, 1.25), @(1.25, 1.30), @(1.25, 1.40), @(1.25, 1.50), @(1.15, 1.30), @(1.30, 1.40))
foreach ($m in $modes) {
  foreach ($th in $thresholds) {
    foreach ($maxLag in 2, 4) {
      $cells = $pairsByMode[$m] | Where-Object { $_.lag -ge 0 -and $_.lag -le $maxLag } | Group-Object tender, year
      $disc = foreach ($c in $cells) {
        $w = @($c.Group | Where-Object { $_.ratio -lt $th[0] } | ForEach-Object ppsqm)
        $k = @($c.Group | Where-Object { $_.ratio -ge $th[1] } | ForEach-Object ppsqm)
        if ($w.Count -ge 3 -and $k.Count -ge 3) { [pscustomobject]@{ tender = ($c.Name -split ', ')[0]; d = 1 - (Median $w) / (Median $k) } }
      }
      $disc = @($disc)
      [void]$grid.Add([pscustomobject]@{
        ambiguity = $m; winner_below = $th[0]; market_from = $th[1]; years_after_lottery = "0-$maxLag"
        cells = $disc.Count; tenders = @($disc.tender | Sort-Object -Unique).Count
        median_discount = if ($disc.Count) { [math]::Round((Median $disc.d), 4) } else { $null }
        min_discount = if ($disc.Count) { [math]::Round(($disc.d | Measure-Object -Minimum).Minimum, 4) } else { $null }
        max_discount = if ($disc.Count) { [math]::Round(($disc.d | Measure-Object -Maximum).Maximum, 4) } else { $null }
      })
    }
  }
}
$grid | Export-Csv "$Root\docs\true_discount_grid_2026-12-16.csv" -NoTypeInformation -Encoding UTF8
$grid | Format-Table -AutoSize | Out-String -Width 200 | Write-Host

# ---------- 6. histogram of the price ratio (first_tender, 0-4 years after the lottery) ----------
$hist = $pairsByMode['first_tender'] | Where-Object { $_.lag -ge 0 -and $_.lag -le 4 } |
  ForEach-Object { [math]::Floor($_.ratio * 20) / 20 } | Group-Object | Sort-Object { [double]$_.Name } |
  ForEach-Object { [pscustomobject]@{ ratio_from = [double]$_.Name; deals = $_.Count } }
$hist | Export-Csv "$Root\docs\true_discount_ratio_histogram_2026-12-16.csv" -NoTypeInformation -Encoding UTF8
$hist | Where-Object { $_.ratio_from -lt 2.5 } | ForEach-Object { '{0,5:N2} {1,4} {2}' -f $_.ratio_from, $_.deals, ('#' * [math]::Ceiling($_.deals / 5)) } | Write-Host
