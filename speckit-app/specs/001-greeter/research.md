# Research: Greeter

No NEEDS CLARIFICATION items remained in Technical Context. These are the design decisions
made while filling it in.

## R1. Test runner

- **Decision**: Add Vitest as a dev dependency with an `npm test` script (`vitest run`).
  Install the latest Vitest release whose peer range supports the project's Vite 8; confirm
  with `npm install` that no peer-dependency warnings appear.
- **Rationale**: Constitution IV requires automated tests for data transformation logic and
  requires the first feature that introduces such logic to add a runner. Vitest shares Vite's
  config and TypeScript handling, so it needs no extra config file.
- **Alternatives considered**: Jest (needs separate TS/ESM transform setup, more config);
  Node's built-in `node:test` (no TS/JSX handling without extra loaders); skipping tests
  (violates Constitution IV).

## R2. Scope of automated tests

- **Decision**: Unit-test only the pure `formatGreeting` function. Verify UI behavior (live
  updates, clear button, keyboard use, screen-reader announcement) by hand with quickstart.md.
- **Rationale**: All branching logic (trim, empty fallback, plain-text output) lives in the
  function. Component tests would need jsdom and Testing Library, which is three more dev
  dependencies for a one-screen app (Constitution V).
- **Alternatives considered**: Vitest + jsdom + @testing-library/react component tests.
  Revisit when a feature adds interaction logic beyond a single state value.

## R3. Greeting computation and state

- **Decision**: Hold the raw input in one `useState<string>` in `Greeter`. Derive the greeting
  during render with `formatGreeting(name)`; do not store it separately.
- **Rationale**: Derived values recomputed on render cannot drift out of sync and meet the
  0.1 s update target trivially (SC-002).
- **Alternatives considered**: Storing the greeting in state, or `useEffect` to sync it
  (redundant state, extra render).

## R4. 50-character limit

- **Decision**: Enforce with the input's `maxLength={50}`, exported as `NAME_MAX_LENGTH`.
- **Rationale**: Native limit blocks typing and pasting past 50 characters with no custom code.
- **Alternatives considered**: Truncating in `onChange` (more code, same result).

## R5. Plain-text rendering

- **Decision**: Render the greeting as a normal JSX text child; never use
  `dangerouslySetInnerHTML`.
- **Rationale**: React escapes text children, so input like `<b>Bo</b>` displays literally
  (FR-006).

## R6. Accessibility

- **Decision**: Visible `<label>` tied to the input (`htmlFor`/`id`); greeting in an element
  with `role="status"` (implicit `aria-live="polite"`); clear button is a native `<button>`
  with `disabled` when the trimmed name is empty, and returns focus to the input after
  clearing.
- **Rationale**: Native elements give keyboard support for free; `role="status"` announces
  greeting changes without interrupting typing (FR-008, SC-004).
- **Alternatives considered**: `aria-live="assertive"` (interrupts on every keystroke).

## R7. Clear-button availability

- **Decision**: Disable the button when the trimmed input is empty, so a field of only spaces
  counts as empty.
- **Rationale**: Matches the edge case "only spaces → treated as empty" and FR-007.
