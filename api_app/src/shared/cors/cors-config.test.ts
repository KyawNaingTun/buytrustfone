import { describe, expect, test } from 'bun:test'
import { isOriginAllowed, parseOriginList } from './cors-config'

describe('parseOriginList', () => {
  test('empty input → matches nothing', () => {
    const m = parseOriginList('')
    expect(m.allowAll).toBe(false)
    expect(m.exact.size).toBe(0)
    expect(m.wildcards).toHaveLength(0)
  })

  test('whitespace and trailing commas are tolerated', () => {
    const m = parseOriginList(' https://a.com , , https://b.com ,')
    expect([...m.exact]).toEqual(['https://a.com', 'https://b.com'])
  })

  test('"*" sets allowAll', () => {
    const m = parseOriginList('https://a.com,*,https://b.com')
    expect(m.allowAll).toBe(true)
  })

  test('"*.foo.com" becomes a wildcard regex', () => {
    const m = parseOriginList('*.foo.com')
    expect(m.wildcards).toHaveLength(1)
  })
})

describe('isOriginAllowed', () => {
  test('exact match wins', () => {
    const m = parseOriginList('https://admin.foo.com,http://localhost:3001')
    expect(isOriginAllowed('https://admin.foo.com', m)).toBe(true)
    expect(isOriginAllowed('http://localhost:3001', m)).toBe(true)
    expect(isOriginAllowed('https://admin.foo.com:443', m)).toBe(false)
    expect(isOriginAllowed('https://other.foo.com', m)).toBe(false)
  })

  test('wildcard subdomain matches one label only', () => {
    const m = parseOriginList('*.foo.com')
    expect(isOriginAllowed('https://admin.foo.com', m)).toBe(true)
    expect(isOriginAllowed('http://staging.foo.com', m)).toBe(true)
    expect(isOriginAllowed('https://admin.foo.com:8080', m)).toBe(true)
    // Two-label sub doesn't match — be explicit if you want it.
    expect(isOriginAllowed('https://a.b.foo.com', m)).toBe(false)
    // Different domain.
    expect(isOriginAllowed('https://foo.com.evil.com', m)).toBe(false)
    // Bare domain (no sub) doesn't match either.
    expect(isOriginAllowed('https://foo.com', m)).toBe(false)
  })

  test('regex special characters in domain are escaped', () => {
    // `.` is literal — `*.a.com` must NOT match `*xax.com` etc.
    const m = parseOriginList('*.a.com')
    expect(isOriginAllowed('https://x.a.com', m)).toBe(true)
    expect(isOriginAllowed('https://xaxcom', m)).toBe(false)
    expect(isOriginAllowed('https://x.aXcom', m)).toBe(false)
  })

  test('"*" allows everything', () => {
    const m = parseOriginList('*')
    expect(isOriginAllowed('https://anywhere.example', m)).toBe(true)
    expect(isOriginAllowed('http://localhost', m)).toBe(true)
  })

  test('mixing exact + wildcard', () => {
    const m = parseOriginList('https://admin.foo.com,*.trustfone.app')
    expect(isOriginAllowed('https://admin.foo.com', m)).toBe(true)
    expect(isOriginAllowed('https://app.trustfone.app', m)).toBe(true)
    expect(isOriginAllowed('https://other.com', m)).toBe(false)
  })
})
