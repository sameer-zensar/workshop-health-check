# Implementation Plan: Greeter

**Branch**: `001-greeter` (no git branch created) | **Date**: 2026-12-07 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-greeter/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

Replace the "Hello, Spec Kit!" starter page with a single-screen greeter: one labelled name
field, a live greeting ("Hello, {name}!" or "Hello, there!" when empty), and a clear button.
The greeting text comes from one pure function so the trimming and fallback rules can be
unit-tested; the component holds the name in local React state. Per Constitution IV, this
feature adds Vitest as the project's test runner, since trimming and fallback are data
transformation logic (see [research.md](./research.md)).

## Technical Context

**Language/Version**: TypeScript ~7.0 (existing), targeting ES2023

**Primary Dependencies**: React 19, React DOM 19 (existing); no new runtime dependencies

**Storage**: N/A (FR-009: nothing is stored; reload starts fresh)

**Testing**: Vitest (new dev dependency) for unit tests of the greeting function; manual
acceptance checks via [quickstart.md](./quickstart.md) for UI behavior

**Target Platform**: Modern evergreen desktop and mobile browsers

**Project Type**: Client-side single-page web app (Vite)

**Performance Goals**: Greeting updates within 0.1 s of each keystroke (SC-002)

**Constraints**: Keyboard-operable, screen-reader announced greeting (FR-008); 50-character
input limit (FR-005); name rendered as plain text (FR-006)

**Scale/Scope**: One screen, one component, one helper function

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle / Gate | Status | Evidence |
|------------------|--------|----------|
| I. Spec-Driven Development | PASS | Approved spec `specs/001-greeter/spec.md` with testable acceptance scenarios; plan traces to FR-001…FR-009 |
| II. Type Safety | PASS | All code in `src/` as TypeScript; no `any`, `!` or ts-ignore introduced. Pre-existing `!` in `src/main.tsx` is noted below and not touched by this feature |
| III. Lint-Clean Code | PASS | New code must pass `npm run lint` with zero errors |
| IV. Verified Behavior | PASS | Greeting rules (trim, fallback) are data transformation → unit-tested with Vitest, added here as the first test runner. UI behavior verified by hand via quickstart |
| V. Simplicity & Minimal Dependencies | PASS | No new runtime dependencies; Vitest is dev-only. One component plus one helper; no state library, router or styling library |
| Technology Constraints | PASS | Stack unchanged; client-side only; npm; basic accessibility covered by FR-008 |
| Quality Gates | PASS | Build, lint and `npm test` must pass before merge |

**Pre-existing note (out of scope)**: `src/main.tsx` uses `document.getElementById('root')!`
without a justifying comment, which conflicts with Principle II. This feature does not change
it; fix it separately or add the comment.

**Post-design re-check (after Phase 1)**: PASS. The design adds no entities beyond in-memory
state, no external interfaces beyond the UI contract, and no runtime dependencies.

## Project Structure

### Documentation (this feature)

```text
specs/001-greeter/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/
│   └── ui-contract.md   # Phase 1 output
├── checklists/
│   └── requirements.md  # From /speckit-specify
└── tasks.md             # Phase 2 output (/speckit-tasks, not created here)
```

### Source Code (repository root)

```text
src/
├── App.tsx              # Replaced: renders <Greeter />
├── Greeter.tsx          # New: name field, live greeting, clear button
├── greeting.ts          # New: formatGreeting(name) pure function + NAME_MAX_LENGTH
├── greeting.test.ts     # New: Vitest unit tests for formatGreeting
├── main.tsx             # Unchanged
└── index.css            # Small additions: field/button layout, long-name wrapping

package.json             # Add "test": "vitest run" script and vitest devDependency
```

**Structure Decision**: Keep the existing single-project Vite layout. Tests sit next to the
code they cover (`*.test.ts` in `src/`), which Vitest finds by default and avoids a separate
`tests/` tree for one file. Vitest reuses `vite.config.ts`, so no extra config file is needed.

## Complexity Tracking

No constitution violations to justify.
