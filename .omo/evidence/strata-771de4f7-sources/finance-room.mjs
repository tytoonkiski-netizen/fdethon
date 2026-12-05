const space = await taskSpace("STRATA reorder and finance documents");
const page = space.page("p1");
await page.goto("https://fdethon-strata.vercel.app/team?view=room");
console.log({spaceId:space.spaceId, page:page.label});
console.log(await page.snapshot({scope:"full_page"}));
