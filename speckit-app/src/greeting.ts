/** Maximum length of the visitor's name (spec FR-005). */
export const NAME_MAX_LENGTH = 50

/**
 * Builds the greeting for a name as typed. Surrounding whitespace is ignored,
 * and an empty or blank name gets the default greeting.
 */
export function formatGreeting(name: string): string {
  const trimmed = name.trim()
  return trimmed === '' ? 'Hello, there!' : `Hello, ${trimmed}!`
}
