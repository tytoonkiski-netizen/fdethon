$ErrorActionPreference = 'Stop'
$sources = Join-Path $PSScriptRoot 'finance-sources'
$dept = '받은 부서 자료_김경일이은빈'
$pay = Import-Csv (Get-ChildItem "$dept/거래처 지급 일정/*.csv") | Where-Object 발주번호 -like 'RO-1118-*'
$costs = Import-Csv "$sources/cost.csv" | Where-Object { $_.구분 -eq '리오더' -and $_.작성일 -notmatch '^10' }
$sizes = Import-Csv "$sources/sizes.csv" | Where-Object 회의일 -eq '2026-11-18'
$versions = @{}
foreach ($version in 'v1','v2') {
    $records = @(foreach ($line in Get-Content -Encoding UTF8 "$sources/MD-2611-07-$version.md") {
        if ($line -notmatch '^\| \d+ \|') { continue }
        $fields = $line.Trim('|').Split('|').Trim()
        [pscustomobject]@{style=$fields[1]; quantity=[long]($fields[3] -replace ','); cost=[long]($fields[4] -replace ','); amount=[long]($fields[5] -replace ',')}
    })
    $versions[$version] = $records
}
$result = foreach ($line in $versions.v2) {
    $po = @($pay | Where-Object 스타일 -eq $line.style)
    $cost = @($costs | Where-Object 스타일코드 -eq $line.style)
    $allocation = ($sizes | Where-Object 품번 -eq $line.style | Measure-Object '리오더 배분수량' -Sum).Sum
    if ($po.Count -ne 1 -or $cost.Count -ne 1) { throw "Nonunique style $($line.style)" }
    $po = $po[0]
    $cost = $cost[0]
    if ($line.quantity -ne $allocation -or $line.amount -ne $po.발주금액 -or $line.amount -ne $line.quantity*$line.cost) { throw "Reconciliation failed for $($line.style)" }
    [pscustomobject]@{style=$line.style; qty=$line.quantity; approvedCost=$line.cost; dec3Cost=[long]$cost.'원가 합계'; costDelta=([long]$cost.'원가 합계'-$line.cost)*$line.quantity; advance=[long]$po.'선금(30%)'; paid=[long]$po.선금지급액; credit=[long]$po.선금지급액-[long]$po.'선금(30%)'; remaining=[long]$po.발주금액-[long]$po.선금지급액; due=$po.잔금예정일; vendorOnPayment=$po.공장; vendorOnCost=$cost.공장}
}
$detail = @{
    invocation='pwsh -NoProfile -File .omo/teams/team-771de4f7/artifacts/finance-check.ps1'
    scope='17 RO-1118 purchase orders, original proposal versions and Nov 18 size allocation. Net balance assumes the stated credit fully offsets settlement and excludes unitemized labor.'
    approvedRowsMatchedToAmountAndAllocation=@($result).Count
    v1Qty=($versions.v1 | Measure-Object quantity -Sum).Sum
    v2Qty=($versions.v2 | Measure-Object quantity -Sum).Sum
    v1Amount=($versions.v1 | Measure-Object amount -Sum).Sum
    v2Amount=($versions.v2 | Measure-Object amount -Sum).Sum
    totals=@($result | Measure-Object costDelta,advance,paid,credit,remaining -Sum | Select-Object Property,Sum)
    netByMonth=@($result | Group-Object {$_.due.Substring(0,7)} | ForEach-Object { [pscustomobject]@{month=$_.Name; count=$_.Count; sum=($_.Group | Measure-Object remaining -Sum).Sum} })
    detail=$result
    sourceHashes=@(Get-FileHash "$sources/*",(Get-ChildItem "$dept/거래처 지급 일정/*.csv").FullName,(Get-ChildItem "$dept/부서 지출 품의/*.csv").FullName | Select-Object Path,Hash)
}
$detail | ConvertTo-Json -Depth 6
