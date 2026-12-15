# Builds the report pages (PBIR) for dashboard/discount_vs_secondhand.Report
param([string]$Report = "C:\Users\omer0\OneDrive\Desktop\Real-estate-data-analysis\dashboard\discount_vs_secondhand.Report")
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
$Names = @{ 'SH City' = 'עיר היד השנייה'; 'Cross Gap' = 'יתרון היד השנייה (₪, שלילי = הזכייה עדיפה)'; 'Distance Shown' = 'מרחק (ק"מ)'; 'NW B Shown' = 'הון נקי: יד שנייה'; 'SH Advantage' = 'יתרון היד השנייה (₪)'; 'V0 B' = 'מחיר יד שנייה ביום ההגרלה'; 'NW B' = 'הון נקי: יד שנייה'; 'NW A' = 'הון נקי: דירה בהנחה'; 'Gap A minus B' = 'הפער (₪)'; 'Gap (K)' = 'הפער (₪)'; 'SH Advantage (K)' = 'יתרון היד השנייה (₪)'; 'Break-even Years' = 'עדיף עד (שנים)'; 'Projects Count' = 'פרויקטים'; 'Discount Used' = 'אחוז ההנחה'; 'city' = 'עיר'; 'P0' = 'מחיר בהנחה'; 'V0' = 'מחיר יד שנייה'; 'VW' = 'שווי במסירה'; 'Paper Gain A' = 'רווח על הנייר'; 'A Rent Paid' = 'שכירות בהמתנה'; 'A Interest Paid' = 'ריבית: בהנחה'; 'B Interest Paid' = 'ריבית: יד שנייה'; 'Tax A' = 'מס רכישה: בהנחה'; 'Tax B' = 'מס: יד שנייה' }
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
      categoryAxis = @([ordered]@{ properties = [ordered]@{ showAxisTitle = (Lit 'false') } })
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
function TextBox($pageDir, $x, $y, $w, $h, $z, $paras) {
  $name = NewId 'txt'
  $ps = foreach ($p in $paras) {
    $size = if ($p.size) { $p.size } else { '15pt' }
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
  Slicer $dir $x $y $w 80 ($z++) 'DiscountScenario' 'Scenario' 'אחוז ההנחה' 'Dropdown' $null $true 'scenario'; $y += 90
  Slicer $dir $x $y $w 95 ($z++) 'Equity' 'Equity' 'הון עצמי' $null (EqFilter 'Equity' 'Equity' '400000D') $false 'equity' '400000D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'MonthlyPayment' 'MonthlyPayment' 'החזר חודשי אפשרי' $null (EqFilter 'MonthlyPayment' 'MonthlyPayment' '6000D') $false 'monthly' '6000D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'Rent' 'Rent' 'שכירות חודשית' $null (EqFilter 'Rent' 'Rent' '4500D') $false 'rent' '4500D'; $y += 100
  Slicer $dir $x $y $w 80 ($z++) 'RentGrowth' 'Level' 'עלייה שנתית בשכירות' 'Dropdown' (InFilter 'RentGrowth' 'Level' "'בינונית (4%)'") $true 'rentgrowth'; $y += 90
  Slicer $dir $x $y $w 95 ($z++) 'WaitYears' 'WaitYears' 'שנות המתנה' $null (EqFilter 'WaitYears' 'WaitYears' '4D') $false 'wait' '4D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'Discount' 'Discount' 'הנחה ידנית (בתרחיש ידני)' $null (EqFilter 'Discount' 'Discount' '0.29D') $false 'discount' '0.29D'; $y += 100
  Slicer $dir $x $y $w 95 ($z++) 'AptSize' 'AptSize' 'גודל דירה (מ"ר)' $null (EqFilter 'AptSize' 'AptSize' '100D') $false 'aptsize' '100D'
}

# ---------- remove old pages ----------
Get-ChildItem $pagesDir -Directory | Remove-Item -Recurse -Force

# ---------- page 1: city comparison ----------
$p1 = NewPage 'page_cities' 'השוואת ערים'
TextBox $p1 20 10 1580 80 1 @(
  @{ text = 'דירה בהנחה או יד שנייה? הפער בהון הנקי ביום המסירה, לפי עיר'; size = '20pt'; bold = $true },
  @{ text = 'מחיר למשתכן, הגרלות 2016–2020. ירוק: עדיף לחכות לדירה בהנחה. כתום: עדיף לקנות יד שנייה. אפור: יד שנייה לא אפשרית בתקציב.'; size = '11pt' }
)
GapChart $p1 'clusteredBarChart' 20 100 1000 960 2 'Projects' 'city' 'הפער בהון הנקי (₪): דירה בהנחה פחות יד שנייה' $true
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
GapChart $p2 'clusteredColumnChart' 20 370 1000 600 8 'WaitAxis' 'Wait Years' 'הפער לפי שנות המתנה (₪)' $false
MultiCard $p2 1040 370 560 600 9 @('P0', 'V0', 'VW', 'Paper Gain A', 'A Rent Paid', 'A Interest Paid', 'B Interest Paid', 'Tax A', 'Tax B', 'Discount Used') 'מאיפה בא הפער'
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
Bar2 $p4 20 350 1000 720 7 'SecondHandCity' 'SH City' 'SH Advantage (K)' '#D85A30' 'ערים שבהן יד שנייה עדיפה: כמה יותר הון נקי (₪)'
Table2 $p4 1040 350 560 720 8 @((PC 'SecondHandCity' 'SH City'), (PM 'Cross Gap'), (PM 'Distance Shown'), (PM 'NW B Shown')) 'Cross Gap' 'כל הערים שאפשר להשוות'
InputColumn $p4 $false
# ---------- page 3: caveats ----------
$p3 = NewPage 'page_notes' 'שיטה והסתייגויות'
TextBox $p3 40 20 1840 1040 1 @(
  @{ text = 'שיטה'; size = '20pt'; bold = $true },
  @{ text = 'המדד: ההון הנקי ביום מסירת הדירה בהנחה = שווי הדירה, פחות יתרת המשכנתא, פחות הוצאות שלא חוזרות (שכירות, ריבית, מס רכישה). אותו תקציב חודשי בשני המסלולים; מה שלא הוצא נחסך.' },
  @{ text = 'דירה בהנחה: 27% ביום ההגרלה, 63% בתשלומים שווים לאורך שנות הבנייה, 10% במסירה, כל תשלום מוצמד למדד תשומות הבנייה. קודם הון עצמי, אחר כך משכנתא. בזמן ההמתנה משלמים שכירות.' },
  @{ text = 'יד שנייה: קונים ביום ההגרלה בשווי השוק (מחיר הקנייה חלקי 1 פחות ההנחה). שני המסלולים עולים בערכם לפי קצב עליית המחירים בעיר, מעסקאות יד שנייה בבניינים בני 2 עד 15 שנה.' },
  @{ text = 'משכנתא: ריבית ממוצעת לא צמודה של בנק ישראל בכל שנה, 30 שנה, שפיצר. מסלול שבו ההחזר החודשי גבוה מהתקציב, או שהמימון מעל 75%, מסומן כלא אפשרי.' },
  @{ text = 'אחוז ההנחה'; size = '20pt'; bold = $true },
  @{ text = 'זה הפרמטר שהכי משפיע על התוצאה. ברירת המחדל 29%: מכירות לזוכים מול מכירות בשוק החופשי באותם מגרשים ובאותה שנה (גוש וחלקה ממכרזי רמ"י), חציון של 18 השוואות, טווח סביר 26%–31% לפי בדיקת רגישות, פיזור בין פרויקטים 10%–56%.' },
  @{ text = 'חלופות: שמרני 21% (ממוצע לפי מרכז המחקר של הכנסת, 2017). גבול עליון: מחיר הקנייה מול חציון היד השנייה בעיר (מנופח, כי הפרויקטים בשולי העיר ובמפרט בסיסי). ידני: כל ערך בין 10% ל-50%.' },
  @{ text = 'הסתייגויות'; size = '20pt'; bold = $true },
  @{ text = 'רטרואקטיבי ולא חיזוי. שנות ההמתנה הן קלט, כי אין מועדי מסירה בפועל. השכירות זהה בכל הערים (המשתמש קובע). ההון העצמי לא מניב תשואה. בלי עמלות. בלי גרייס במשכנתא.' },
  @{ text = 'יד שנייה בעיר אחרת: המחיר ביום ההגרלה הוא שווי השוק של הדירה בהנחה, כפול היחס בין חציוני היד השנייה בשתי הערים, והוא עולה לפי קצב העלייה בעיר האחרת. מוצגות רק ערים ברדיוס שנבחר מעיר המגורים (קו אווירי בין מרכזי היישובים, קובץ היישובים של הלמ"ס). השכירות זהה, וההחלטה היא גם על מקום מגורים (עבודה, משפחה).' },
  @{ text = 'רק ערים עם לפחות 30 עסקאות יד שנייה בכל שנה מההגרלה ועד 2024 (433 מתוך 725 פרויקטים). ערי פריפריה רבות בחוץ. קובץ העסקאות הממשלתי מכסה רק חלק מהעסקאות. נתונים עד 2024.' },
  @{ text = 'מקורות: מאגר עסקאות הנדל"ן הממשלתי, אתר ההגרלות של משרד השיכון, אתר המכרזים של רמ"י, הלמ"ס (מדד תשומות הבנייה), בנק ישראל (ריבית), רשות המסים (מס רכישה).'; size = '10pt' }
)

# ---------- pages.json ----------
Save (Join-Path $pagesDir 'pages.json') ([ordered]@{
  '$schema' = 'https://developer.microsoft.com/json-schemas/fabric/item/report/definition/pagesMetadata/1.1.0/schema.json'
  pageOrder = @('page_cities', 'page_city', 'page_cross', 'page_notes')
  activePageName = 'page_cities'
})
"done: $script:n visuals"
