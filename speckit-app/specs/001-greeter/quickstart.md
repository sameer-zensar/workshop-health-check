# Quickstart: Greeter

Validation guide proving the feature works end to end. Element names follow
[contracts/ui-contract.md](./contracts/ui-contract.md).

## Prerequisites

- Node.js and npm installed
- From the repo root: `npm install`

## Automated checks (quality gates)

```sh
npm run build   # type-check + production build: must succeed
npm run lint    # oxlint: zero errors
npm test        # Vitest: all formatGreeting tests pass
```

## Manual acceptance checks

Run `npm run dev` and open the printed local URL.

| # | Step | Expected | Covers |
|---|------|----------|--------|
| 1 | Load the page | "Hello, there!" shown; name field empty; Clear disabled | US1-3, FR-004, FR-007 |
| 2 | Type `Asha` | "Hello, Asha!" appears as you type, no submit | US1-1, FR-002, FR-003 |
| 3 | Change it to `Ravi` | "Hello, Ravi!" | US1-2 |
| 4 | Click Clear | Field empty, "Hello, there!", focus back in field, Clear disabled | US2-1, US2-2 |
| 5 | Type only spaces | "Hello, there!"; Clear disabled | Edge: spaces |
| 6 | Type `  Asha ` | "Hello, Asha!" | Edge: trimming |
| 7 | Paste a 60-character string | Only 50 characters accepted; greeting wraps, no horizontal scroll | FR-005, edge: long name |
| 8 | Type `<b>Bo</b>`, then `Zoë`, then `李雷` | Each shown literally, no bold text | FR-006 |
| 9 | Keyboard only: Tab to field, type, Tab to Clear, press Enter/Space | Works with no mouse | FR-008, SC-004 |
| 10 | With a screen reader (VoiceOver: Cmd+F5), type a name | Greeting change is announced | FR-008 |
| 11 | Type a name, reload | Page starts fresh with "Hello, there!" | FR-009 |

All 11 rows passing satisfies SC-003.
