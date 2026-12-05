$ErrorActionPreference = 'Stop'
$root = (Resolve-Path '받은 부서 자료_김경일이은빈').Path
function FileIn([string]$folder) {
    $files = @(Get-ChildItem -LiteralPath (Join-Path $root $folder) -File)
    if ($files.Count -ne 1) { throw "Expected one source in $folder" }
    return $files[0].FullName
}
$crm = FileIn 'CRM 발송 기록'
$promo = FileIn '연간 프로모션 계획표'
$styles = FileIn '상품등록 시트'
$channel = FileIn '채널별 조회·전환 리포트'
$transfers = FileIn '매장 간 재고 이동(RT) 요청'
$coupon = @(Import-Csv -Encoding utf8 $crm | Where-Object 쿠폰코드 -eq FW1127)
if ($coupon.Count -ne 1 -or $coupon[0].'발송 수' -ne '95419' -or $coupon[0].'열람 수' -ne '49246' -or $coupon[0].'클릭 수' -ne '') {throw 'Coupon row changed'}
$product = $coupon[0].'랜딩 상품'
$styleRows = @(Select-String -LiteralPath $styles -SimpleMatch $product -Encoding utf8)
if ($styleRows.Count -ne 2 -or @($styleRows | Where-Object Line -notmatch 'ST26FPT004').Count -gt 0) {throw 'Style identity mismatch'}
'# FW1127 / ST26FPT004'
'Invocation: pwsh -NoProfile -File .omo/teams/team-771de4f7/artifacts/market-check.ps1'
foreach ($f in $crm,$promo,$styles,$channel,$transfers) {
    [IO.Path]::GetRelativePath((Get-Location).Path,$f) + ' SHA256=' + (Get-FileHash -LiteralPath $f).Hash
}
Select-String -LiteralPath $promo -Pattern '블랙프라이데이' -Encoding utf8 | ForEach-Object { "line $($_.LineNumber) $($_.Line)" }
Select-String -LiteralPath $crm -SimpleMatch 'FW1127' -Encoding utf8 | ForEach-Object { "line $($_.LineNumber) $($_.Line)" }
$styleRows | ForEach-Object { "line $($_.LineNumber) $($_.Line)" }
$records = @(Import-Csv -LiteralPath $channel -Encoding utf8 | Where-Object { $_.'채널' -eq '자사몰(카페24)' -and $_.'상품명' -eq $product })
if (@($records.'채널상품번호' | Sort-Object -Unique) -ne 'P0001044') {throw 'Channel identity mismatch'}
foreach ($window in @(@('2026-11-20','2026-11-23',2753,93),@('2026-11-27','2026-11-30',3344,104))) {
    $period = @($records | Where-Object { $_.'일자' -ge $window[0] -and $_.'일자' -le $window[1] })
    $views = ($period | Measure-Object '조회수' -Sum).Sum
    $orders = ($period | Measure-Object '구매건수' -Sum).Sum
    if (@($period.'일자' | Sort-Object -Unique).Count -ne 4 -or $period.Count -ne 4 -or $views -ne $window[2] -or $orders -ne $window[3]) {throw 'Totals differ from independent source-line sums'}
    $period | ConvertTo-Csv -NoTypeInformation
    'Period {0} to {1}: views={2}, purchases={3}, purchases/views={4:P3}' -f $window[0],$window[1],$views,$orders,($orders/$views)
}
$rt = @(Get-Content -LiteralPath $transfers -Encoding utf8)
foreach ($line in 969,973,974,993,995,996) { "RT line $line $($rt[$line-1])" }
if ($rt[972] -notmatch '코듀로이 브라운 L' -or $rt[973] -notmatch '없어요' -or $rt[994] -notmatch '코듀로이 와이드 팬츠 갈색 L' -or $rt[995] -notmatch '없음') { throw 'RT records mismatch' }
'PASS: one coupon row, unique observed Cafe24 product identity, both four-day windows, both matched RT denials.'
'Boundary: channel report counts purchases from all sources. CRM click blank. No coupon-use or linked offline purchase/foregone revenue observed.'
