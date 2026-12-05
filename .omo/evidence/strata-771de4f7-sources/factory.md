# ST26FKN001 production and QC

The initial order and reorder are distinct. The production ledger records 7,100 initial units dispatched September 9. The MD's delay memo cites a September 8 expected receipt and estimates 518 sales lost. Its estimated loss and attribution to the factory cannot be verified from the receipt. On September 17 the supplier notified logistics of a September 21 delivery, which matches the four receipts at 13:34 that day. The later production row records a 2,852-unit reorder, December 3 order date, November 19 advance receipt of fabric and January 22 estimated completion.

| Initial order color | Factory packing, pieces | 3PL receipt, pieces | Receipt minus packing |
| --- | ---: | ---: | ---: |
| Burgundy | 1,297 | 1,300 | +3 |
| Charcoal | 1,297 | 1,300 | +3 |
| Melange grey | 1,301 | 1,300 | −1 |
| Ivory | 3,205 | 3,200 | −5 |
| Total | 7,100 | 7,100 | 0 |

All four receipt rows were marked uninspected. In the defect ledger, the September 21 burgundy row records 105 held. The September 22 charcoal row records 15 held then passed. Each repeats the same 7,100 intake total. The records do not establish a verified sellable quantity or lot-wide release date. Both judgments cite a revision lacking documentation. The style's M size spec lists body length 67 cm and chest half-width 60 cm, both ±1 cm. The QC standard lists the same nominal values with ±1.5 cm. The discrepancy merits a version check. Individual measurements linking these tolerances to the holds are unavailable.

Suggested decision: reconcile the four colors at warehouse intake, route the effective spec and lot disposition to QC for sign-off, and pass released quantities to MD for allocation. Measure time from receipt to sign-off, separately from supplier dispatch to warehouse receipt. The September 8 target and September 17 supplier update should remain independently traceable.

Replay from the repository root with `& ./.omo/teams/team-771de4f7/artifacts/factory-check.ps1`. The script reads the locally supplied department CSVs and checks the original production, delay, intake, packing, QC and size rows. The transcript includes the source records and ten passing comparisons. [Reproduction](factory-check.ps1) · [Recorded output](../../../evidence/strata-factory-check.txt)
