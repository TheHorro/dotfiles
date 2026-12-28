.pragma library

// Ranks an item against the lowercase query q; 0 means no match
function score(it, q) {
  const name = it.name.toLowerCase()
  if (name === q)
    return 1000
  if (name.startsWith(q))
    return 800
  if (name.split(/[\s\-_.\/]+/).some(w => w.startsWith(q)))
    return 600
  if (name.includes(q))
    return 400
  if (it.sub.toLowerCase().includes(q))
    return 150
  if (it.kind === "drun") {
    const e = it.data
    const extra = ((e.keywords || []).join(" ") + " " + (e.categories || []).join(" ")).toLowerCase()
    if (extra.includes(q))
      return 200
  }
  // letters of q appear in order somewhere in the name
  let i = 0
  for (const c of name)
    if (i < q.length && c === q[i])
      i++
  return i === q.length ? 50 : 0
}

// Removes desktop-entry field codes like %u or %F from a command
function stripFieldCodes(argv) {
  return argv.filter(a => !/^%[a-zA-Z]$/.test(a))
}

// Scores, filters and sorts items; hist(item) adds a bonus for frequently used ones
function rank(items, q, hist) {
  return items.map((it, i) => ({ it: it, i: i, s: score(it, q) }))
    .filter(x => x.s > 0)
    .map(x => ({ it: x.it, i: x.i, s: x.s + (hist ? Math.min(hist(x.it), 20) * 5 : 0) }))
    .sort((a, b) => b.s - a.s || a.i - b.i)
    .map(x => x.it)
}
