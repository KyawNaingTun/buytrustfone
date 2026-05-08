// Split the big countries seed into ~50-row batches so each chunk fits
// comfortably in an MCP migration payload.

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const outDir = join(here, 'seed_chunks')
mkdirSync(outDir, { recursive: true })

const all = readFileSync(join(here, 'seed_countries.sql'), 'utf8')

// Find the start of values list — everything up to and including ") values\n".
const valuesIdx = all.indexOf(') values\n')
if (valuesIdx < 0) throw new Error('could not find ") values\\n" anchor')
const header = all.slice(0, valuesIdx + ') values\n'.length)

// Body: rows separated by ',\n', terminated by ';\n' before the setval call.
const setvalIdx = all.indexOf(';\n-- Make sure')
const body = all.slice(valuesIdx + ') values\n'.length, setvalIdx)
const trailer = all.slice(setvalIdx + 1) // skip the ';' to re-add per chunk

// Split into rows by joining on '),(' would corrupt apostrophes; instead
// look at top-level parens. The generator emits one row per `(...)` separated
// by `,\n`. Splitting on `),\n(` is safe because `,\n` only appears between
// rows, never inside a value (the JSON is single-line in the source).
const rows = body
  .trim()
  .split(/\),\n\(/)
  .map((r, i, arr) => {
    if (i === 0) return r.endsWith(')') ? r : r + ')'
    if (i === arr.length - 1) return '(' + r
    return '(' + r + ')'
  })

console.log(`split into ${rows.length} rows`)

const batchSize = 50
let chunk = 0
for (let i = 0; i < rows.length; i += batchSize) {
  chunk++
  const slice = rows.slice(i, i + batchSize)
  const out = header + slice.join(',\n') + ';\n'
  writeFileSync(join(outDir, `chunk_${String(chunk).padStart(2, '0')}.sql`), out)
}

// Last file gets the setval too
writeFileSync(
  join(outDir, `chunk_99_setval.sql`),
  trailer.trimStart(),
)

console.log(`wrote ${chunk} chunks + setval to ${outDir}`)
