$ErrorActionPreference = 'Stop'
$base = '받은 부서 자료_김경일이은빈'
function Read-Source ([string]$folder, [string]$pattern = '*.csv') {
    $file = @(Get-ChildItem -LiteralPath (Join-Path $base $folder) -Filter $pattern -File)
    if ($file.Count -ne 1) { throw "Ambiguous source in $folder" }
    Import-Csv -LiteralPath $file[0].FullName -Encoding utf8
}
function Check ([bool]$condition, [string]$scenario) {
    if (-not $condition) { throw $scenario }
    "PASS | $scenario"
}
$sku = 'ST26FKN001'
$progress = @(Read-Source '생산 진척표' | Where-Object 스타일코드 -eq $sku)
$initial = $progress | Where-Object 구분 -eq '초도'
$reorder = $progress | Where-Object 구분 -eq '리오더'
$memo = Read-Source '생산 지연 메모' | Where-Object 품번 -eq $sku
$notice = Read-Source '입고 예정 · 패킹리스트' '입고예정_통보*.csv' | Where-Object { $_.PSObject.Properties.Value -contains $sku }
$packing = @(Read-Source '입고 예정 · 패킹리스트' '0921*ST26FKN001*.csv')
$intake = @(Read-Source '3PL 입고 대장' | Where-Object { $_.입고일자 -eq '2026-09-21' -and $_.화주품번 -like "$sku-*" })
$qc = @(Read-Source '불량 판정 기록' | Where-Object { $_.품명 -eq '오버핏 케이블 니트' -and $_.품번 -in $sku,'FKN001' })
$spec = @(Read-Source '사이즈 스펙 시트' | Where-Object { $_.스타일번호 -eq $sku -and $_.부위 -in '총장(HPS)','가슴단면' })
$standard = Get-Content -LiteralPath (Get-ChildItem -LiteralPath (Join-Path $base '검품 기준서') -Filter '*.csv').FullName -Encoding utf8
"Source rows | initial and reorder"
$initial,$reorder,$memo,$notice | ForEach-Object { $_ | ConvertTo-Json -Compress }
"Source rows | intake and judgements"
$intake + $qc + $spec | ForEach-Object { $_ | ConvertTo-Json -Compress }
$standard | Where-Object { $_ -like "$sku,*" -or $_ -like '검사 원칙,*' }
Check ($progress.Count -eq 2 -and $initial.수량 -eq '7,100' -and $initial.출고 -eq '9/9' -and $reorder.수량 -eq '2,852') 'Initial order and Dec reorder are separate rows'
Check ($memo.내용 -match '09/08 → 실입고 09/21' -and $memo.'기다린 날(요청일부터)' -eq (([datetime]'2026-09-21')-([datetime]'2026-09-08')).Days) 'MD initial target to receipt is 13 calendar days'
$packingTotal = ($packing | Measure-Object 'TTL PCS' -Sum).Sum
$receivedTotal = ($intake | Measure-Object '입고수량' -Sum).Sum
Check ($packing.Count -eq 12 -and $intake.Count -eq 4 -and $packingTotal -eq 7100 -and $receivedTotal -eq 7100) '12 packing rows and four receipts each sum to 7,100'
$colors = @(@('BURGUNDY','버건디',1297,1300),@('CHARCOAL','차콜',1297,1300),@('GREY MEL','멜란지 그레이',1301,1300),@('IVORY','아이보리',3205,3200))
foreach ($color in $colors) {
    $packed = ($packing | Where-Object COLOR -eq $color[0] | Measure-Object 'TTL PCS' -Sum).Sum
    $received = ($intake | Where-Object 컬러 -eq $color[1]).입고수량
    Check ($packed -eq $color[2] -and [int]$received -eq $color[3]) ("{0}: packing={1}, receipt={2}, receipt-minus-packing={3}" -f $color[0],$packed,$received,([int]$received-$packed))
}
Check (@($intake | Where-Object { $_.검수상태 -eq '미검품' -and $_.입고시각 -eq '13:34' }).Count -eq 4) 'Each Sep 21 13:34 row is uninspected'
Check ($qc.Count -eq 2 -and $qc[0].불량수량 -eq '105' -and $qc[0].판정 -eq '보류' -and $qc[1].불량수량 -eq '15' -and $qc[1].판정 -eq '보류→합격') 'Two QC dispositions cover different colors and dates'
Check ($spec.Count -eq 2 -and @($spec | Where-Object { $_.'편차(±)' -eq '1.0' -and $_.단위 -eq 'cm' }).Count -eq 2 -and @($standard | Where-Object { $_ -like "$sku,*" -and $_ -match '총장 67±1.5 / 가슴단면 60±1.5' }).Count -eq 1) 'Size spec and inspection standard use different tolerances on body length and chest'
