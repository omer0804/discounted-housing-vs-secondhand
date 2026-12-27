# Builds the report pages (PBIR) for dashboard/discount_vs_secondhand.Report
# Run only while the PBIP report is closed in Power BI Desktop: it deletes and rewrites every page.
param([string]$Report = (Join-Path $PSScriptRoot 'discount_vs_secondhand.Report'))
$ErrorActionPreference = 'Stop'
$def = Join-Path $Report 'definition'
$pagesDir = Join-Path $def 'pages'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$script:n = 0
function NewId($p) { $script:n++; return ('{0}{1:d4}' -f $p, $script:n) }
function Save($path, $obj) {
  $dir = Split-Path $path; if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
  [IO.File]::WriteAllText($path, ($obj | ConvertTo-Json -Depth 100), $utf8)
}
function Lit($v) { [ordered]@{ expr = [ordered]@{ Literal = [ordered]@{ Value = $v } } } }
function Str($s) { Lit ("'" + ($s -replace "'", "''") + "'") }
function Col($e, $p) { [ordered]@{ Column = [ordered]@{ Expression = [ordered]@{ SourceRef = [ordered]@{ Entity = $e } }; Property = $p } } }
function Meas($p) { [ordered]@{ Measure = [ordered]@{ Expression = [ordered]@{ SourceRef = [ordered]@{ Entity = 'Projects' } }; Property = $p } } }
$Names = @{ 'SH City' = 'עיר היד השנייה'; 'Cross Gap' = 'יתרון יד שנייה (₪)'; 'Distance Shown' = 'מרחק (ק"מ)'; 'NW B Shown' = 'הון נקי: יד שנייה'; 'SH Advantage' = 'יתרון היד השנייה (₪)'; 'V0 B' = 'מחיר קנייה: יד שנייה'; 'NW B' = 'הון נקי: יד שנייה'; 'NW A' = 'הון נקי: דירה בהנחה'; 'Gap A minus B' = 'הפער (₪)'; 'Gap (K)' = 'הפער (אלפי ₪)'; 'SH Advantage (K)' = 'יתרון היד השנייה (אלפי ₪)'; 'Break-even Years' = 'עדיף עד (שנים)'; 'Projects Count' = 'פרויקטים'; 'Discount Used' = 'אחוז ההנחה'; 'city' = 'עיר'; 'P0' = 'מחיר החוזה (בהנחה)'; 'V0' = 'שווי שוק בהגרלה: בהנחה'; 'VW' = 'שווי במסירה: בהנחה'; 'Paper Gain A' = 'רווח על הנייר'; 'A Rent Paid' = 'שכירות בהמתנה'; 'A Interest Paid' = 'ריבית: בהנחה'; 'B Interest Paid' = 'ריבית: יד שנייה'; 'Tax A' = 'מס רכישה: בהנחה'; 'Tax B' = 'מס רכישה: יד שנייה'; 'Gap Part (K)' = 'רכיב בפער (אלפי ₪)'; 'Part' = 'רכיב'; 'A Contractor Cost' = 'תשלומים לקבלן (מוצמד)' }
function Proj($field, $e, $p) { $o = [ordered]@{ field = $field; queryRef = "$e.$p"; nativeQueryRef = $p }; if ($Names.ContainsKey($p)) { $o.displayName = $Names[$p] }; return $o }
function PC($e, $p) { Proj (Col $e $p) $e $p }
function PCA($e, $p) { $o = PC $e $p; $o.active = $true; return $o }
function PM($p) { Proj (Meas $p) 'Projects' $p }
function TitleObj($text, $size = 14) {
  [ordered]@{
    title = @([ordered]@{ properties = [ordered]@{ show = (Lit 'true'); text = (Str $text); fontSize = (Lit ("{0}D" -f $size)); alignment = (Str 'right') } })
    subTitle = @([ordered]@{ properties = [ordered]@{ show = (Lit 'false') } })
  }
}
function Container($name, $x, $y, $w, $h, $z, $visual, $filterConfig = $null) {
  $c = [ordered]@{
    '$schema' = 'https://developer.microsoft.com/json-schemas/fabric/item/report/definition/visualContainer/2.15.0/schema.json'
    name = $name
    position = [ordered]@{ x = $x; y = $y; z = $z; height = $h; width = $w; tabOrder = $z }
    visual = $visual
  }
  if ($filterConfig) { $c.filterConfig = $filterConfig }
  return $c
}
function InFilter($e, $p, $litValue) {
  [ordered]@{ filter = [ordered]@{ filter = [ordered]@{
    Version = 2
    From = @([ordered]@{ Name = 's'; Entity = $e; Type = 0 })
    Where = @([ordered]@{ Condition = [ordered]@{ In = [ordered]@{
      Expressions = @([ordered]@{ Column = [ordered]@{ Expression = [ordered]@{ SourceRef = [ordered]@{ Source = 's' } }; Property = $p } })
      Values = @(, @([ordered]@{ Literal = [ordered]@{ Value = $litValue } }))
    } } })
  } } }
}
function EqFilter($e, $p, $litValue) {
  [ordered]@{ filter = [ordered]@{ filter = [ordered]@{
    Version = 2
    From = @([ordered]@{ Name = 's'; Entity = $e; Type = 0 })
    Where = @([ordered]@{ Condition = [ordered]@{ Comparison = [ordered]@{
      ComparisonKind = 0
      Left = [ordered]@{ Column = [ordered]@{ Expression = [ordered]@{ SourceRef = [ordered]@{ Source = 's' } }; Property = $p } }
      Right = [ordered]@{ Literal = [ordered]@{ Value = $litValue } }
    } } })
  } } }
}
# Slicer. $mode: 'Dropdown', 'Basic' (list) or $null (what-if slider). $sel: selection object or $null
function Slicer($pageDir, $x, $y, $w, $h, $z, $e, $p, $title, $mode, $sel, $single, $sync, $num = $null) {
  $name = NewId 'slc'
  $objects = [ordered]@{}
  if ($mode) { $objects.data = @([ordered]@{ properties = [ordered]@{ mode = (Str $mode) } }) }
  if ($num) { $objects.data = @([ordered]@{ properties = [ordered]@{ numericStart = (Lit $num) } }) }
  if ($single -eq 'loose') { $objects.selection = @([ordered]@{ properties = [ordered]@{ singleSelect = (Lit 'true'); strictSingleSelect = (Lit 'false') } }) }
  elseif ($single) { $objects.selection = @([ordered]@{ properties = [ordered]@{ singleSelect = (Lit 'true'); strictSingleSelect = (Lit 'true') } }) }
  if ($sel) { $objects.general = @([ordered]@{ properties = $sel }) }
  $objects.header = @([ordered]@{ properties = [ordered]@{ show = (Lit 'false') } })
  $visual = [ordered]@{
    visualType = 'slicer'
    query = [ordered]@{ queryState = [ordered]@{ Values = [ordered]@{ projections = @(PCA $e $p) } } }
    objects = $objects
    visualContainerObjects = (TitleObj $title 11)
    drillFilterOtherVisuals = $true
  }
  if ($sync) { $visual.syncGroup = [ordered]@{ groupName = $sync; fieldChanges = $true; filterChanges = $true } }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
function Card($pageDir, $x, $y, $w, $h, $z, $measure, $title, $fontSize = 28) {
  $name = NewId 'crd'
  $visual = [ordered]@{
    visualType = 'card'
    query = [ordered]@{ queryState = [ordered]@{ Values = [ordered]@{ projections = @(PM $measure) } } }
    objects = [ordered]@{
      labels = @([ordered]@{ properties = [ordered]@{ fontSize = (Lit ("{0}D" -f $fontSize)); labelDisplayUnits = (Lit '1D') } })
      categoryLabels = @([ordered]@{ properties = [ordered]@{ show = (Lit 'false') } })
    }
    visualContainerObjects = (TitleObj $title 12)
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
function ColorByMeasure() {
  return ,@([ordered]@{
    properties = [ordered]@{ fill = [ordered]@{ solid = [ordered]@{ color = [ordered]@{ expr = (Meas 'Gap Color') } } } }
    selector = [ordered]@{ data = @([ordered]@{ dataViewWildcard = [ordered]@{ matchingOption = 1 } }) }
  })
}
function GapChart($pageDir, $type, $x, $y, $w, $h, $z, $catE, $catP, $title, $sortByMeasure) {
  $name = NewId 'cht'
  $query = [ordered]@{ queryState = [ordered]@{
    Category = [ordered]@{ projections = @(PCA $catE $catP) }
    Y = [ordered]@{ projections = @(PM 'Gap (K)') }
  } }
  if ($sortByMeasure) {
    $query.sortDefinition = [ordered]@{ sort = @([ordered]@{ field = (Meas 'Gap (K)'); direction = 'Descending' }); isDefaultSort = $true }
  } else {
    $query.sortDefinition = [ordered]@{ sort = @([ordered]@{ field = (Col $catE $catP); direction = 'Ascending' }); isDefaultSort = $true }
  }
  $visual = [ordered]@{
    visualType = $type
    query = $query
    objects = [ordered]@{
      dataPoint = (ColorByMeasure)
      labels = @([ordered]@{ properties = [ordered]@{ show = (Lit 'true'); labelDisplayUnits = (Lit '1D'); labelPrecision = (Lit '0L') } })
      legend = @([ordered]@{ properties = [ordered]@{ show = (Lit 'false') } })
      categoryAxis = @([ordered]@{ properties = [ordered]@{ showAxisTitle = (Lit 'false'); axisType = (Str 'Categorical') } })
      valueAxis = @([ordered]@{ properties = [ordered]@{ showAxisTitle = (Lit 'false'); labelDisplayUnits = (Lit '1D') } })
    }
    visualContainerObjects = (TitleObj $title 14)
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
function Table($pageDir, $x, $y, $w, $h, $z, $title) {
  $name = NewId 'tbl'
  $visual = [ordered]@{
    visualType = 'tableEx'
    query = [ordered]@{
      queryState = [ordered]@{ Values = [ordered]@{ projections = @(
        (PC 'Projects' 'city'), (PM 'Gap A minus B'), (PM 'Break-even Years'), (PM 'Projects Count'), (PM 'Discount Used')
      ) } }
      sortDefinition = [ordered]@{ sort = @([ordered]@{ field = (Meas 'Gap A minus B'); direction = 'Descending' }); isDefaultSort = $true }
    }
    objects = [ordered]@{ total = @([ordered]@{ properties = [ordered]@{ totals = (Lit 'false') } }) }
    visualContainerObjects = (TitleObj $title 14)
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
# Waterfall of the gap: the parts (GapParts table) add up to the gap, shown as the total bar
function GapWaterfall($pageDir, $x, $y, $w, $h, $z, $title) {
  $name = NewId 'cht'
  $visual = [ordered]@{
    visualType = 'waterfallChart'
    query = [ordered]@{
      queryState = [ordered]@{ Category = [ordered]@{ projections = @(PCA 'GapParts' 'Part') }; Y = [ordered]@{ projections = @(PM 'Gap Part (K)') } }
      sortDefinition = [ordered]@{ sort = @([ordered]@{ field = (Col 'GapParts' 'Part'); direction = 'Ascending' }); isDefaultSort = $true }
    }
    objects = [ordered]@{
      labels = @([ordered]@{ properties = [ordered]@{ show = (Lit 'true'); labelDisplayUnits = (Lit '1D'); labelPrecision = (Lit '0L') } })
      legend = @([ordered]@{ properties = [ordered]@{ show = (Lit 'false') } })
      categoryAxis = @([ordered]@{ properties = [ordered]@{ showAxisTitle = (Lit 'false') } })
      valueAxis = @([ordered]@{ properties = [ordered]@{ showAxisTitle = (Lit 'false'); labelDisplayUnits = (Lit '1D'); totalsEnabled = (Lit 'false') } })
      sentimentColors = @([ordered]@{ properties = [ordered]@{
        increaseFill = [ordered]@{ solid = [ordered]@{ color = (Lit "'#1D9E75'") } }
        decreaseFill = [ordered]@{ solid = [ordered]@{ color = (Lit "'#D85A30'") } }
        totalFill = [ordered]@{ solid = [ordered]@{ color = (Lit "'#5F5E5A'") } }
      } })
    }
    visualContainerObjects = (TitleObj $title 14)
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
function MultiCard($pageDir, $x, $y, $w, $h, $z, $measures, $title) {
  $name = NewId 'mrc'
  $visual = [ordered]@{
    visualType = 'multiRowCard'
    query = [ordered]@{ queryState = [ordered]@{ Values = [ordered]@{ projections = @($measures | % { PM $_ }) } } }
    visualContainerObjects = (TitleObj $title 14)
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
function TextBox($pageDir, $x, $y, $w, $h, $z, $paras, $defSize = '13pt') {
  $name = NewId 'txt'
  $ps = foreach ($p in $paras) {
    $size = if ($p.size) { $p.size } else { $defSize }
    $style = [ordered]@{ fontSize = $size }
    if ($p.bold) { $style.fontWeight = 'bold' }
    [ordered]@{ textRuns = @([ordered]@{ value = ([string][char]0x200F + $p.text + [char]0x200F); textStyle = $style }); horizontalTextAlignment = 'right' }
  }
  $visual = [ordered]@{
    visualType = 'textbox'
    objects = [ordered]@{ general = @([ordered]@{ properties = [ordered]@{ paragraphs = @($ps) } }) }
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
function NewPage($id, $display) {
  $dir = Join-Path $pagesDir $id
  if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
  Save (Join-Path $dir 'page.json') ([ordered]@{
    '$schema' = 'https://developer.microsoft.com/json-schemas/fabric/item/report/definition/page/2.1.0/schema.json'
    name = $id; displayName = $display; displayOption = 'FitToPage'; height = 1080; width = 1920
  })
  return $dir
}
# Right-hand input column, shared (synced) across the two analysis pages
function InputColumn($dir, $withYear) {
  $x = 1620; $w = 285; $z = 100; $y = 10
  if ($withYear) {
    Slicer $dir $x $y $w 80 ($z++) 'Projects' 'lottery_year' 'שנת הגרלה' 'Dropdown' (InFilter 'Projects' 'lottery_year' '2017L') $true 'year'; $y += 90
  }
  Slicer $dir $x $y $w 80 ($z++) 'DiscountScenario' 'Scenario' 'תרחיש ההנחה' 'Dropdown' (InFilter 'DiscountScenario' 'Scenario' "'29%: מכירות באותם מגרשים'") $true 'scenario'; $y += 90
  Slicer $dir $x $y $w 95 ($z++) 'Equity' 'Equity' 'הון עצמי' $null (EqFilter 'Equity' 'Equity' '400000D') $false 'equity' '400000D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'MonthlyPayment' 'MonthlyPayment' 'תקציב דיור חודשי (שכירות + משכנתא)' $null (EqFilter 'MonthlyPayment' 'MonthlyPayment' '6000D') $false 'monthly' '6000D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'Rent' 'Rent' 'שכירות חודשית' $null (EqFilter 'Rent' 'Rent' '4500D') $false 'rent' '4500D'; $y += 100
  Slicer $dir $x $y $w 80 ($z++) 'RentGrowth' 'Level' 'עלייה שנתית בשכירות' 'Dropdown' (InFilter 'RentGrowth' 'Level' "'בינונית (4%)'") $true 'rentgrowth'; $y += 90
  Slicer $dir $x $y $w 95 ($z++) 'WaitYears' 'WaitYears' 'שנות המתנה' $null (EqFilter 'WaitYears' 'WaitYears' '4D') $false 'wait' '4D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'Discount' 'Discount' 'הנחה מותאמת (%)' $null (EqFilter 'Discount' 'Discount' '0.29D') $false 'discount' '0.29D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'AptSize' 'AptSize' 'גודל דירה (מ"ר)' $null (EqFilter 'AptSize' 'AptSize' '100D') $false 'aptsize' '100D'
}

# ---------- remove old pages ----------
Get-ChildItem $pagesDir -Directory | Remove-Item -Recurse -Force

# ---------- page 1: city comparison ----------
$p1 = NewPage 'page_cities' 'השוואת ערים'
TextBox $p1 20 10 1580 80 1 @(
  @{ text = 'דירה בהנחה או יד שנייה? הפער בהון הנקי ביום המסירה, לפי עיר'; size = '20pt'; bold = $true },
  @{ text = 'מחיר למשתכן, בדיעבד: מה היה עדיף למי שזכה בשנה שנבחרה. ירוק: הדירה בהנחה. כתום: יד שנייה ביום ההגרלה. אפור: אין השוואה (מסלול שלא עובר את בדיקת המימון במודל, או חסרים נתונים).'; size = '11pt' }
)
GapChart $p1 'clusteredBarChart' 20 100 1000 960 2 'Projects' 'city' 'הפער בהון הנקי (אלפי ₪): דירה בהנחה פחות יד שנייה' $true
Table $p1 1040 100 560 760 3 'פירוט לפי עיר'
Card $p1 1040 870 560 190 4 'Data Note' 'מקור' 14
InputColumn $p1 $true

# ---------- page 2: one city ----------
$p2 = NewPage 'page_city' 'עיר אחת'
TextBox $p2 20 10 1180 70 1 @(
  @{ text = 'כדאי לי לחכות לדירה בהנחה?'; size = '20pt'; bold = $true },
  @{ text = 'בוחרים עיר ושנת הגרלה, ומזינים את הפרופיל בצד ימין.'; size = '11pt' }
)
Slicer $p2 1210 10 190 80 2 'Projects' 'lottery_year' 'שנת הגרלה' 'Dropdown' (InFilter 'Projects' 'lottery_year' '2017L') $true 'year'
Slicer $p2 1410 10 190 80 3 'Projects' 'city' 'עיר' 'Dropdown' (InFilter 'Projects' 'city' "'אשקלון'") $true 'city'
Card $p2 20 100 1580 110 4 'Verdict' 'המסקנה' 24
Card $p2 20 220 520 140 5 'NW A' 'הון נקי ביום המסירה: דירה בהנחה (₪)'
Card $p2 550 220 520 140 6 'NW B' 'הון נקי ביום המסירה: יד שנייה (₪)'
Card $p2 1080 220 520 140 7 'Gap A minus B' 'הפער לטובת הדירה בהנחה (₪)'
GapChart $p2 'clusteredColumnChart' 20 370 500 600 8 'WaitAxis' 'Wait Years' 'הפער לפי שנות המתנה (אלפי ₪)' $false
GapWaterfall $p2 530 370 500 600 11 'מאיפה בא הפער (אלפי ₪): הרכיבים מסתכמים לפער'
# The numbers behind the gap: a grid of small cards (a multi-row card cuts the Hebrew labels)
$facts = @('P0', 'V0', 'A Contractor Cost', 'VW', 'Paper Gain A', 'A Rent Paid', 'A Interest Paid', 'B Interest Paid', 'Tax A', 'Tax B', 'Discount Used')
for ($i = 0; $i -lt $facts.Count; $i++) {
  $fx = 1040 + 285 * (($i + 1) % 2); $fy = 370 + 100 * [math]::Floor($i / 2)
  Card $p2 $fx $fy 275 92 (40 + $i) $facts[$i] $Names[$facts[$i]] 18
}
Card $p2 20 980 1580 90 10 'Data Note' 'מקור' 12
InputColumn $p2 $false

function Bar2($pageDir, $x, $y, $w, $h, $z, $catE, $catP, $measure, $color, $title) {
  $name = NewId 'cht'
  $visual = [ordered]@{
    visualType = 'clusteredBarChart'
    query = [ordered]@{
      queryState = [ordered]@{ Category = [ordered]@{ projections = @(PCA $catE $catP) }; Y = [ordered]@{ projections = @(PM $measure) } }
      sortDefinition = [ordered]@{ sort = @([ordered]@{ field = (Meas $measure); direction = 'Descending' }); isDefaultSort = $true }
    }
    objects = [ordered]@{
      dataPoint = @([ordered]@{ properties = [ordered]@{ fill = [ordered]@{ solid = [ordered]@{ color = (Lit "'$color'") } } } })
      labels = @([ordered]@{ properties = [ordered]@{ show = (Lit 'true'); labelDisplayUnits = (Lit '1D'); labelPrecision = (Lit '0L') } })
      legend = @([ordered]@{ properties = [ordered]@{ show = (Lit 'false') } })
      categoryAxis = @([ordered]@{ properties = [ordered]@{ showAxisTitle = (Lit 'false') } })
      valueAxis = @([ordered]@{ properties = [ordered]@{ showAxisTitle = (Lit 'false'); labelDisplayUnits = (Lit '1D') } })
    }
    visualContainerObjects = (TitleObj $title 14)
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}
function Table2($pageDir, $x, $y, $w, $h, $z, $cols, $sortMeasure, $title) {
  $name = NewId 'tbl'
  $visual = [ordered]@{
    visualType = 'tableEx'
    query = [ordered]@{
      queryState = [ordered]@{ Values = [ordered]@{ projections = @($cols) } }
      sortDefinition = [ordered]@{ sort = @([ordered]@{ field = (Meas $sortMeasure); direction = 'Descending' }); isDefaultSort = $true }
    }
    objects = [ordered]@{ total = @([ordered]@{ properties = [ordered]@{ totals = (Lit 'false') } }) }
    visualContainerObjects = (TitleObj $title 14)
    drillFilterOtherVisuals = $true
  }
  Save (Join-Path $pageDir "visuals\$name\visual.json") (Container $name $x $y $w $h $z $visual)
}

# ---------- page: second-hand in another city ----------
$p4 = NewPage 'page_cross' 'יד שנייה בעיר אחרת'
TextBox $p4 20 10 1180 70 1 @(
  @{ text = 'זכיתי בדירה בהנחה. אולי עדיף לקנות יד שנייה בעיר אחרת?'; size = '20pt'; bold = $true },
  @{ text = 'בוחרים את העיר שבה זכיתם. הגרף מציג ערים ברדיוס שבחרתם מעיר המגורים, שבהן קניית יד שנייה ביום ההגרלה משאירה יותר הון נקי ביום המסירה.'; size = '11pt' }
)
Slicer $p4 1210 10 190 80 2 'Projects' 'lottery_year' 'שנת הגרלה' 'Dropdown' (InFilter 'Projects' 'lottery_year' '2017L') $true 'year'
Slicer $p4 1410 10 190 80 3 'Projects' 'city' 'העיר שבה זכיתי' 'Dropdown' (InFilter 'Projects' 'city' "'אשקלון'") $true 'city'
Card $p4 20 100 1580 100 4 'Cross Summary' 'השורה התחתונה' 22
Card $p4 20 210 520 130 5 'NW A' 'הון נקי ביום המסירה: הדירה בהנחה (₪)'
Card $p4 550 210 500 130 6 'Data Note' 'מקור' 12
Slicer $p4 1060 210 260 80 9 'HomeCity' 'Home City' 'עיר מגורים (ריק = עיר הזכייה)' 'Dropdown' $null 'loose' $null
Slicer $p4 1330 210 270 95 10 'Radius' 'Value' 'רדיוס (ק"מ)' $null (EqFilter 'Radius' 'Value' '75D') $false $null '75D'
Bar2 $p4 20 350 1000 720 7 'SecondHandCity' 'SH City' 'SH Advantage (K)' '#D85A30' 'ערים שבהן יד שנייה עדיפה: כמה יותר הון נקי (אלפי ₪)'
Table2 $p4 1040 350 560 720 8 @((PC 'SecondHandCity' 'SH City'), (PM 'Cross Gap'), (PM 'Distance Shown'), (PM 'NW B Shown')) 'Cross Gap' 'כל הערים שאפשר להשוות (שלילי: הזכייה עדיפה)'
InputColumn $p4 $false
# ---------- page 3: caveats ----------
$p3 = NewPage 'page_notes' 'שיטה והסתייגויות'
TextBox $p3 40 20 1840 1040 1 @(
  @{ text = 'על המודל'; size = '20pt'; bold = $true },
  @{ text = 'פרויקט ניתוח נתונים לתיק עבודות. המודל מפשט את המציאות בכוונה: הוא משווה שני מסלולים על נתוני עבר אמיתיים, ואינו מחשבון משכנתאות או בדיקת זכאות לאשראי.' },
  @{ text = 'המדד: ההון הנקי ביום מסירת הדירה בהנחה = שווי הדירה, פחות יתרת המשכנתא, ועוד המזומן שנשאר בצד (הון עצמי שלא הלך על הדירה, וחיסכון מתקציב הדיור החודשי). שני המסלולים מתחילים מאותו הון עצמי ומאותו תקציב, ולכן הפער ביניהם נקבע מהשווי ומהכסף שהלך ולא יחזור: שכירות, ריבית ומס רכישה. החזר קרן המשכנתא אינו הוצאה, כי הוא מקטין את החוב באותו סכום.' },
  @{ text = 'דירה בהנחה: מחיר החוזה הוא המחיר באתר ההגרלות, ועוד מע"מ והצמדה למדד תשומות הבנייה עד יום ההגרלה. 27% ביום ההגרלה, 63% בתשלומים שנתיים שווים לאורך הבנייה, 10% במסירה, כל תשלום מוצמד למדד. קודם הון עצמי, אחר כך משכנתא. בזמן ההמתנה משלמים שכירות.' },
  @{ text = 'המענק ביישובי פריפריה (40,000 או 60,000 ₪) לא נכנס לשווי השוק: הוא מקטין את התשלום הראשון של הזוכה, ולכן נכנס ישירות להון הנקי.' },
  @{ text = 'יד שנייה: קונים ביום ההגרלה לפי חציון המחיר למ"ר בעסקאות יד שנייה בעיר הקנייה באותה שנה (בניינים בני 2 עד 15 שנה), כפול גודל הדירה. אחוז ההנחה לא משפיע על המחיר הזה. שתי הדירות עולות לפי קצב עליית המחירים בעיר שלהן, מאותן עסקאות.' },
  @{ text = 'משכנתא: הריבית הממוצעת של בנק ישראל למשכנתאות לא צמודות בכל שנה, 30 שנה, שפיצר. בדיקת המימון: עד 75% מהשווי, והחזר חודשי עד התקציב. זה קירוב, לא אישור שמשפחה תקבל משכנתא.' },
  @{ text = 'שווי השוק של הדירה בהנחה נגזר ממחיר החוזה ומאחוז ההנחה, ומחיר היד השנייה הוא חציון העיר. לכן גם באותה עיר, שבה קצב העלייה זהה, נשאר הפרש בשווי ביום המסירה. גרף המפל מציג אותו בנפרד מהפרש מחיר הקנייה.' },
  @{ text = 'אחוז ההנחה'; size = '20pt'; bold = $true },
  @{ text = 'הפרמטר שהכי משפיע על התוצאה. ברירת המחדל, 29%, היא אומדן מחקרי: מכירות זולות מול יקרות באותם מגרשים ובאותה שנה (גוש וחלקה ממכרזי רמ"י), 18 השוואות. החלוקה לזוכים ולשוק נעשתה לפי המחיר עצמו, ולכן זה לא זיהוי ודאי של העסקאות. בספים אחרים האומדן זז, בעיקר כלפי מעלה.' },
  @{ text = 'חלופות: 21% (ממוצע לפי מרכז המחקר של הכנסת), גבול עליון לפי חציון העיר (מנופח), או הנחה מותאמת בין 10% ל-50%. המחוון "הנחה מותאמת (%)" משפיע רק כשבוחרים את התרחיש הזה.' },
  @{ text = 'הסתייגויות, ואיך הן משפיעות'; size = '20pt'; bold = $true },
  @{ text = 'שנות ההמתנה הן קלט, כי אין מועדי מסירה בפועל. עיכוב בבנייה מוסיף שכירות ומקטין את היתרון של הדירה בהנחה.' },
  @{ text = 'אין בדיקת נזילות בזמן הבנייה: כשהשכירות וההחזר עוברים את התקציב, החיסכון יורד מתחת לאפס בלי עלות מימון. בתקציב צפוף זה מחמיא לדירה בהנחה. גרייס, שלא נכלל, היה פועל בכיוון ההפוך.' },
  @{ text = 'בלי תחזוקה, שדרוגים, ביטוחים, עמלות ותשואה על החיסכון. דירת מחיר למשתכן נמסרת במפרט בסיסי, כך שעלות השדרוגים מקטינה את היתרון שלה.' },
  @{ text = 'רק ערים עם לפחות 30 עסקאות יד שנייה בכל שנה מההגרלה ועד 2024: 425 פרויקטים ב-29 ערים. ערי פריפריה רבות בחוץ, וקובץ העסקאות מכסה רק חלק מהעסקאות. פרויקטים מוזלים נבנים לא פעם בשולי העיר, וקצב העלייה שלהם עשוי להיות שונה מהממוצע העירוני. גם מחיר היד השנייה הוא חציון עירוני, כך שהפער כולל הבדלי מיקום, מפרט וגודל בין הדירות.' },
  @{ text = 'בדיעבד: התוצאות מראות מה היה עדיף בהגרלות שכבר היו. בהשוואה בין ערים, העיר המנצחת נבחרת לפי מחירי עבר, ולכן היתרון שלה לא בהכרח יחזור.' },
  @{ text = 'מקורות: מאגר עסקאות הנדל"ן הממשלתי, אתר ההגרלות של משרד השיכון, אתר המכרזים של רמ"י, הלמ"ס (מדד תשומות הבנייה, קובץ היישובים), בנק ישראל (ריבית), רשות המסים (מס רכישה).'; size = '12pt' }
) '15pt'
# Second-hand purchase price, in the free slot of the page 2 grid (added last, so the other visual names stay the same)
Card $p2 1040 870 275 92 51 'V0 B' $Names['V0 B'] 18
# ---------- pages.json ----------
Save (Join-Path $pagesDir 'pages.json') ([ordered]@{
  '$schema' = 'https://developer.microsoft.com/json-schemas/fabric/item/report/definition/pagesMetadata/1.1.0/schema.json'
  pageOrder = @('page_cities', 'page_city', 'page_cross', 'page_notes')
  activePageName = 'page_cities'
})
"done: $script:n visuals"
