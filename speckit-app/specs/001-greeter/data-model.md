# Data Model: Greeter

All data is in-memory UI state. Nothing is persisted or transmitted (FR-009).

## Name (input state)

| Field | Type | Rules |
|-------|------|-------|
| `name` | string | Raw text as typed. Initial value `""`. Max 50 characters (FR-005). Any characters allowed. |

**Derived**

- `trimmedName = name.trim()`
- `isEmpty = trimmedName === ""` controls the default greeting and the clear button's
  disabled state.

## Greeting (derived, not stored)

`formatGreeting(name: string): string`

| Input | Output |
|-------|--------|
| `""` | `Hello, there!` |
| `"   "` | `Hello, there!` |
| `"Asha"` | `Hello, Asha!` |
| `"  Asha "` | `Hello, Asha!` |
| `"Zoë"` / `"李雷"` | `Hello, Zoë!` / `Hello, 李雷!` |
| `"<b>Bo</b>"` | `Hello, <b>Bo</b>!` (shown literally) |

Only leading and trailing whitespace is trimmed; inner spaces are kept (`"Mary Ann"` →
`Hello, Mary Ann!`).

## State transitions

```text
Empty ──type non-blank──▶ Named ──edit──▶ Named
  ▲                         │
  └──── clear / delete all / only spaces
```

- **Empty**: greeting `Hello, there!`; clear button disabled.
- **Named**: greeting `Hello, {trimmedName}!`; clear button enabled.
- **Clear action**: sets `name` to `""` and returns focus to the field.
