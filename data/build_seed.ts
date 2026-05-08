// One-shot generator: reads the legacy countries pg_dump + Myanmar
// states/cities JSON and emits trimmed INSERTs that match our slim
// `countries / states / cities` schema. Output written next to this file
// as `seed_countries.sql` and `seed_states_cities.sql`.

import { readFileSync, writeFileSync } from 'node:fs'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))

// ---------------------------------------------------------------------------
// Tokeniser for a Postgres VALUES tuple. Handles single-quoted strings with
// '' escapes and unquoted literals (NULL, numbers, JSON-as-string already
// consumed inside the surrounding quotes).
// ---------------------------------------------------------------------------
type Token = string | null

function parseValuesTuple(payload: string): Token[] {
  const out: Token[] = []
  let i = 0
  const n = payload.length

  const skipWs = () => {
    while (i < n && (payload[i] === ' ' || payload[i] === '\t' || payload[i] === '\n')) i++
  }

  while (i < n) {
    skipWs()
    if (i >= n) break
    const ch = payload[i]

    if (ch === ',') { i++; continue }

    if (ch === "'") {
      // quoted string, handle '' as literal apostrophe
      i++
      let buf = ''
      while (i < n) {
        if (payload[i] === "'") {
          if (payload[i + 1] === "'") { buf += "'"; i += 2; continue }
          i++
          break
        }
        buf += payload[i]
        i++
      }
      out.push(buf)
      continue
    }

    // unquoted literal: NULL or number, terminated by , or end of input
    let buf = ''
    while (i < n && payload[i] !== ',') {
      buf += payload[i]
      i++
    }
    const trimmed = buf.trim()
    out.push(trimmed === 'NULL' ? null : trimmed)
  }

  return out
}

// ---------------------------------------------------------------------------
// Countries
// ---------------------------------------------------------------------------
// Source column order (32 cols):
//  0: id, 1: name, 2: iso3, 3: numeric_code, 4: iso2, 5: phonecode,
//  6: capital, 7: currency, 8: currency_name, 9: currency_symbol,
//  10: tld, 11: native, 12: population, 13: gdp, 14: region, 15: region_id,
//  16: subregion, 17: subregion_id, 18: nationality, 19: area_sq_km,
//  20: postal_code_format, 21: postal_code_regex, 22: timezones,
//  23: translations, 24: latitude, 25: longitude, 26: emoji, 27: emojiU,
//  28: created_at, 29: updated_at, 30: flag, 31: wikiDataId

const sql = readFileSync(join(here, 'countries.sql'), 'utf8')

function pgEscape(v: string | null): string {
  if (v === null) return 'NULL'
  return "'" + v.replaceAll("'", "''") + "'"
}

function pgNumeric(v: string | null): string {
  return v === null || v === '' ? 'NULL' : v
}

function pgJsonOrNull(v: string | null): string {
  if (v === null || v === '') return 'NULL'
  return pgEscape(v) + '::jsonb'
}

const countryRows: string[] = []
let parsed = 0

for (const line of sql.split('\n')) {
  const m = line.match(/^INSERT INTO public\.countries VALUES \((.*)\);\s*$/)
  if (!m) continue
  const tuple = parseValuesTuple(m[1])
  if (tuple.length < 28) {
    console.warn(`skipping malformed row (got ${tuple.length} cols): ${line.slice(0, 80)}…`)
    continue
  }
  const id = tuple[0]
  const name = tuple[1]
  const iso3 = tuple[2]
  const iso2 = tuple[4]
  const phonecode = tuple[5]
  const capital = tuple[6]
  const currency = tuple[7]
  const currencySymbol = tuple[9]
  const native = tuple[11]
  const region = tuple[14]
  const subregion = tuple[16]
  const translations = tuple[23]
  const latitude = tuple[24]
  const longitude = tuple[25]
  const emoji = tuple[26]
  const isEnabled = id === '151' ? 'true' : 'false'

  countryRows.push(
    `(${id}, ${pgEscape(name)}, ${pgEscape(iso2)}, ${pgEscape(iso3)}, ` +
      `${pgEscape(phonecode)}, ${pgEscape(capital)}, ${pgEscape(currency)}, ` +
      `${pgEscape(currencySymbol)}, ${pgEscape(native)}, ${pgEscape(region)}, ` +
      `${pgEscape(subregion)}, ${pgNumeric(latitude)}, ${pgNumeric(longitude)}, ` +
      `${pgEscape(emoji)}, ${pgJsonOrNull(translations)}, ${isEnabled})`,
  )
  parsed++
}

const countriesHeader = `-- 250 countries imported from data/countries.sql.
-- Only Myanmar (id=151) is enabled by default; toggle others via admin.
insert into public.countries (
  id, name, iso2, iso3, phonecode, capital, currency, currency_symbol,
  native_name, region, subregion, latitude, longitude, emoji, translations,
  is_enabled
) values
`

writeFileSync(
  join(here, 'seed_countries.sql'),
  countriesHeader + countryRows.join(',\n') + ';\n' +
    `-- Make sure the sequence is past the seeded ids.\n` +
    `select setval('public.countries_id_seq', (select max(id) from public.countries));\n`,
)

console.log(`countries: parsed ${parsed} rows`)

// ---------------------------------------------------------------------------
// States
// ---------------------------------------------------------------------------
type StateJson = { id: number; title: string; title_mm: string; deleted_at: string | null }
const states = JSON.parse(readFileSync(join(here, 'states.json'), 'utf8')) as StateJson[]
const stateRows = states
  .filter((s) => s.deleted_at === null)
  .map(
    (s) =>
      `(${s.id}, 151, ${pgEscape(s.title)}, ${pgEscape(s.title_mm)})`,
  )

// ---------------------------------------------------------------------------
// Cities
// ---------------------------------------------------------------------------
type CityJson = {
  id: number
  title: string
  title_mm: string
  state_id: number
  deleted_at: string | null
}
const cities = JSON.parse(readFileSync(join(here, 'cities.json'), 'utf8')) as CityJson[]
const validStateIds = new Set(states.filter((s) => s.deleted_at === null).map((s) => s.id))
// Dedupe by (state_id, normalised English name) — source has a few literal
// duplicates we don't want to surface in pickers. Keep the row with the
// lowest id so existing references stay stable.
const seen = new Set<string>()
const dedupedCities = [...cities]
  .filter((c) => c.deleted_at === null && validStateIds.has(c.state_id))
  .sort((a, b) => a.id - b.id)
  .filter((c) => {
    const key = `${c.state_id}|${c.title.trim().toLowerCase()}`
    if (seen.has(key)) return false
    seen.add(key)
    return true
  })
const cityRows = dedupedCities.map(
  (c) =>
    `(${c.id}, ${c.state_id}, ${pgEscape(c.title)}, ${pgEscape(c.title_mm)})`,
)

writeFileSync(
  join(here, 'seed_states_cities.sql'),
  `-- Myanmar (country_id=151) states and townships.\n` +
    `insert into public.states (id, country_id, name, name_my) values\n` +
    stateRows.join(',\n') + ';\n' +
    `select setval('public.states_id_seq', (select max(id) from public.states));\n\n` +
    `insert into public.cities (id, state_id, name, name_my) values\n` +
    cityRows.join(',\n') + ';\n' +
    `select setval('public.cities_id_seq', (select max(id) from public.cities));\n`,
)

console.log(`states: ${stateRows.length}, cities: ${cityRows.length}`)
