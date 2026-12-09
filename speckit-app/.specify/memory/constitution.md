# speckit-app Constitution

## Core Principles

### I. Spec-Driven Development

Every feature MUST go through the Spec Kit flow before code is written: `/speckit-specify` →
`/speckit-plan` → `/speckit-tasks` → `/speckit-implement`. Each spec MUST state user stories
with testable acceptance criteria. Code changes that implement behavior not described in an
approved spec MUST NOT be merged; amend the spec first.

Rationale: the spec is the source of truth, so intent stays reviewable and traceable from
requirement to task to code.

### II. Type Safety

All application code MUST be TypeScript under `src/` and MUST compile with zero errors via
`tsc -b`. Explicit `any`, non-null assertions (`!`), and `@ts-ignore`/`@ts-expect-error` MUST
NOT be used unless an inline comment explains why no typed alternative exists. Compiler checks
in `tsconfig.app.json` (unused locals/parameters, erasable syntax only, no switch fallthrough)
MUST NOT be relaxed without a constitution amendment.

Rationale: the type checker is the project's first and cheapest correctness gate.

### III. Lint-Clean Code

`npm run lint` (oxlint) MUST report zero errors. New warnings MUST be fixed or suppressed with
an inline justification. React rules of hooks are enforced as errors; components MUST follow
them. Lint rules MUST NOT be disabled project-wide without a constitution amendment.

Rationale: consistent, mechanically enforced style keeps review focused on behavior.

### IV. Verified Behavior

Every acceptance criterion in a spec MUST be verifiable, and its verification method MUST be
named in the plan. Non-trivial logic (state transitions, data transformation, validation) MUST
be covered by automated tests. The first feature that introduces such logic MUST add a test
runner as part of its plan. Purely presentational changes MAY be verified by running the app
and checking the acceptance criteria by hand, recorded in the task notes.

Rationale: the project currently ships no test runner; this principle requires one as soon as
there is logic worth testing, without forcing infrastructure before it is needed.

### V. Simplicity & Minimal Dependencies

Build the simplest thing that satisfies the spec (YAGNI). New runtime dependencies MUST be
justified in the plan's Complexity Tracking with the alternative considered (usually: write it
or use the platform). Prefer React and browser built-ins over libraries. Abstractions MUST have
at least two concrete uses before they are introduced.

Rationale: this is a small, teachable app; every dependency and layer adds cost to read and
maintain.

## Technology Constraints

- Stack: React 19, TypeScript 7, Vite 8, oxlint. Changing any of these MUST be a planned,
  spec-backed decision.
- The app is a client-side single-page app served from `index.html`; adding a server, backend
  or SSR MUST be justified in a plan.
- Package management uses npm with the committed `package-lock.json`; other package managers
  MUST NOT be introduced.
- Secrets, credentials and environment-specific values MUST NOT be committed; use `*.local`
  env files, which are git-ignored.
- UI MUST meet basic accessibility: semantic elements, labelled inputs, keyboard operability.

## Development Workflow & Quality Gates

Before a change is merged, all of the following MUST pass:

1. `npm run build` (type-check and production build) succeeds.
2. `npm run lint` reports zero errors.
3. Automated tests pass, once a test runner exists (Principle IV).
4. The change traces to a task in the feature's `tasks.md`, and its acceptance criteria are
   verified.
5. Review confirms compliance with this constitution; any deviation is recorded in the plan's
   Complexity Tracking with justification.

Generated artifacts (`dist/`, `node_modules/`) MUST NOT be committed.

## Governance

This constitution supersedes other project practices. Where a spec, plan or task conflicts with
it, the constitution wins until it is amended.

- **Amendments**: proposed through `/speckit-constitution`, with a Sync Impact Report describing
  the change, and committed with a message of the form
  `docs: amend constitution to vX.Y.Z (<summary>)`.
- **Versioning**: semantic versioning. MAJOR for removing or redefining a principle; MINOR for
  adding a principle or section or materially expanding guidance; PATCH for clarifications and
  wording.
- **Compliance**: `/speckit-plan` MUST run a Constitution Check gate before design and again
  after it. `/speckit-analyze` findings that conflict with this constitution are treated as
  critical. Reviewers MUST reject changes that violate a principle without a recorded
  justification.

**Version**: 1.0.0 | **Ratified**: 2026-12-07 | **Last Amended**: 2026-12-07
