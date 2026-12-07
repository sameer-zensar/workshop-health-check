---

description: "Task list for the Greeter feature"
---

# Tasks: Greeter

**Input**: Design documents from `/specs/001-greeter/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/ui-contract.md, quickstart.md

**Tests**: Included for `formatGreeting` only. Constitution IV requires automated tests for data
transformation logic, and research.md R1–R2 scopes them to that function. UI behavior is
verified by hand with quickstart.md.

**Organization**: Tasks are grouped by user story so each story can be implemented and tested
on its own.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2)
- Paths are relative to the `speckit-app/` project root (single project, per plan.md)

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Add the test runner chosen in research.md R1

- [X] T001 Install Vitest as a dev dependency (`npm install -D vitest`), choosing the latest release whose peer range supports the project's Vite 8; confirm no peer-dependency warnings and that `package.json` and `package-lock.json` are updated
- [X] T002 Add a `"test": "vitest run"` script to `package.json` (no separate Vitest config; it reuses `vite.config.ts`)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: The greeting rule both stories rely on (US1 shows it; US2 restores the default)

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T003 Write failing unit tests in `src/greeting.test.ts` covering every row of the Greeting input/output table in data-model.md (empty, spaces only, plain name, leading/trailing spaces, accented and non-Latin names, `<b>Bo</b>` returned literally, inner spaces kept as in `Mary Ann`) and asserting `NAME_MAX_LENGTH === 50`; run `npm test` and confirm they fail
- [X] T004 Implement `src/greeting.ts` per contracts/ui-contract.md (module contract): export `NAME_MAX_LENGTH` (data-model.md `Name.name`) and pure `formatGreeting(name: string): string`; run `npm test` and confirm T003 passes

**Checkpoint**: Greeting rule implemented and tested; UI work can begin

---

## Phase 3: User Story 1 - Greet a visitor by name (Priority: P1) 🎯 MVP

**Goal**: The visitor types a name and sees "Hello, {name}!" live, with "Hello, there!" when empty.

**Independent Test**: `npm run dev`, type `Asha`, see "Hello, Asha!"; change to `Ravi`, see "Hello, Ravi!"; clear the text, see "Hello, there!" (quickstart.md rows 1–3, 5–8, 11).

### Implementation for User Story 1

- [X] T005 [US1] Create `src/Greeter.tsx`: hold the raw input in `useState<string>("")` (data-model.md `Name.name`; research.md R3, so the greeting is derived during render, not stored); render a visible `<label>` "Your name" tied to the input via `htmlFor`/`id`, a placeholder such as "Type your name", `maxLength={NAME_MAX_LENGTH}` (research.md R4), and the result of `formatGreeting(name)` as a plain JSX text child inside an element with `role="status"` (research.md R5–R6)
- [X] T006 [US1] Replace the starter content in `src/App.tsx` so it renders `<main>` containing `<Greeter />` and nothing else from "Hello, Spec Kit!"
- [X] T007 [P] [US1] Update `src/index.css` so the field and greeting stack vertically with comfortable spacing, and the greeting wraps long names (`overflow-wrap: anywhere`) without horizontal scrolling on narrow screens

**Checkpoint**: User Story 1 works on its own and is the MVP

---

## Phase 4: User Story 2 - Start over (Priority: P2)

**Goal**: One action empties the field and restores the default greeting.

**Independent Test**: Type a name, press Clear: the field is empty, "Hello, there!" shows, focus is back in the field, and Clear is disabled (quickstart.md row 4).

### Implementation for User Story 2

- [X] T008 [US2] Add a native `<button type="button">Clear</button>` after the input in `src/Greeter.tsx`: `disabled` when `name.trim() === ""` (research.md R7, data-model.md `Name.name`); on click set `name` to `""` and move focus back to the input using a `useRef` (research.md R6); tab order is field → Clear (contracts/ui-contract.md)
- [X] T009 [P] [US2] Style the Clear button in `src/index.css`, including a visibly distinct disabled state and a visible keyboard focus outline

**Checkpoint**: User Stories 1 and 2 both work

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Quality gates and documentation

- [X] T010 Run `npm run build`, `npm run lint` and `npm test` from the project root; fix any errors so all three pass with zero errors (constitution quality gates 1–3)
- [ ] T011 Run every manual check in `specs/001-greeter/quickstart.md` (rows 1–11) against `npm run dev` and record pass/fail for each under a "Validation notes" heading at the end of this file (constitution IV)
- [X] T012 [P] Update `README.md` to describe the greeter and add `npm test` to the command list

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies
- **Foundational (Phase 2)**: Depends on Setup (needs Vitest). Blocks all user stories
- **US1 (Phase 3)**: Depends on Foundational
- **US2 (Phase 4)**: Depends on Foundational. It edits `src/Greeter.tsx`, so in practice it runs after T005
- **Polish (Phase 5)**: Depends on US1 and US2

### Within each phase

- T001 → T002 (same file, `package.json`)
- T003 → T004 (tests first, then implementation)
- T005 → T006 (App imports Greeter); T007 can run alongside T005/T006
- T008 after T005 (same file); T009 can run alongside T008
- T010 → T011; T012 can run any time in Phase 5

### Parallel Opportunities

- T007 [P] alongside T005–T006 (CSS vs TSX files)
- T009 [P] alongside T008
- T012 [P] alongside T010–T011

---

## Parallel Example: User Story 1

```bash
# After T004 completes:
Task: "Create src/Greeter.tsx with labelled input, live greeting and status region"   # T005
Task: "Update src/index.css for vertical layout and long-name wrapping"                # T007
# Then:
Task: "Render <Greeter /> from src/App.tsx"                                            # T006
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Phase 1: Setup (T001–T002)
2. Phase 2: Foundational (T003–T004)
3. Phase 3: US1 (T005–T007)
4. **Stop and validate**: run quickstart rows 1–3, 5–8 and 11

### Incremental Delivery

1. Setup + Foundational → tested greeting rule
2. Add US1 → live greeter (MVP)
3. Add US2 → Clear button
4. Polish → quality gates pass, quickstart recorded, README updated

---

## Notes

- [P] tasks = different files, no dependencies
- Do not use `any`, `!` or `@ts-ignore` in new code (constitution II)
- The pre-existing `!` in `src/main.tsx` is out of scope (see plan.md)
- Commit after each phase

---

## Validation notes

Recorded 2026-12-07 during `/speckit-implement`.

**Automated gates (T010)**: `npm run build` ✓, `npm run lint` ✓ (0 warnings, 0 errors),
`npm test` ✓ (9/9).

**Quickstart (T011)**: partially verified. No interactive browser was available, so the
initial render was checked via server-side rendering and the dev server was smoke-tested.

| Row | Status | Evidence |
|-----|--------|----------|
| 1 | ✓ Pass | Rendered markup: empty field, "Hello, there!" in `role="status"`, Clear `disabled` |
| 2, 3, 5, 6, 8 | ✓ Logic only | Greeting rules covered by unit tests; live typing not exercised in a browser |
| 7 | ◐ Partial | `maxLength="50"` present in markup; wrapping (`overflow-wrap: anywhere`) not visually checked |
| 4, 9, 10, 11 | ☐ Pending | Need a person: click Clear and focus return, keyboard-only use, screen reader, reload |

T011 stays open until rows 2–11 are checked by hand in a browser.
