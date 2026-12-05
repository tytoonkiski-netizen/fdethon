const p = (await taskSpace(9)).page("p1");
for (const [ref,name] of [["@271","MD-2610-03-v1.md"],["@273","MD-2611-07-v1.md"],["@275","MD-2611-07-v2.md"],["@164","cost.csv"],["@233","reorder-calculation.csv"]]) {
  const pending = p.waitForEvent("download",{timeout:30000});
  await p.click(ref,{label:"Download finance source document"});
  const d = await pending;
  await d.saveAs("D:/project/fdethon/.omo/teams/team-771de4f7/artifacts/finance-sources/"+name);
  console.log(name,d.suggestedFilename());
}
