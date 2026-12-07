import { describe, expect, it } from 'vitest'
import { formatGreeting, NAME_MAX_LENGTH } from './greeting.ts'

describe('formatGreeting', () => {
  it.each([
    ['', 'Hello, there!'],
    ['   ', 'Hello, there!'],
    ['Asha', 'Hello, Asha!'],
    ['  Asha ', 'Hello, Asha!'],
    ['Zoë', 'Hello, Zoë!'],
    ['李雷', 'Hello, 李雷!'],
    ['<b>Bo</b>', 'Hello, <b>Bo</b>!'],
    ['Mary Ann', 'Hello, Mary Ann!'],
  ])('formats %j as %j', (name, expected) => {
    expect(formatGreeting(name)).toBe(expected)
  })
})

describe('NAME_MAX_LENGTH', () => {
  it('is 50', () => {
    expect(NAME_MAX_LENGTH).toBe(50)
  })
})
