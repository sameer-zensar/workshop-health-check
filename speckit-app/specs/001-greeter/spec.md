# Feature Specification: Greeter

**Feature Branch**: none (no branch hook configured; spec lives in `specs/001-greeter`)

**Created**: 2026-12-07

**Status**: Draft

**Input**: User description: "make a very small react app a greeter is enough."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Greet a visitor by name (Priority: P1)

A visitor opens the app, types their name into a single field, and immediately sees a friendly
greeting that uses that name, for example "Hello, Asha!".

**Why this priority**: This is the whole feature. Without it there is no greeter.

**Independent Test**: Open the app, type a name, and confirm the greeting shows that exact name.

**Acceptance Scenarios**:

1. **Given** the app is open and the name field is empty, **When** the visitor types "Asha",
   **Then** the page shows "Hello, Asha!".
2. **Given** a greeting for "Asha" is shown, **When** the visitor changes the name to "Ravi",
   **Then** the greeting updates to "Hello, Ravi!" without any further action.
3. **Given** the app has just opened, **When** the visitor has not typed anything, **Then** the
   page shows the default greeting "Hello, there!" and the field invites them to enter a name.

---

### User Story 2 - Start over (Priority: P2)

A visitor who has typed a name can clear it with one action and return to the default greeting.

**Why this priority**: Useful for demos and shared screens, but the greeter works without it.

**Independent Test**: Type a name, use the clear action, and confirm the field is empty and the
default greeting is back.

**Acceptance Scenarios**:

1. **Given** the field contains "Asha", **When** the visitor uses the clear action, **Then** the
   field is empty and the page shows "Hello, there!".
2. **Given** the field is empty, **When** the visitor looks at the clear action, **Then** it is
   unavailable.

---

### Edge Cases

- Name is only spaces: treated as empty, so the default greeting is shown.
- Name has leading or trailing spaces: they are trimmed in the greeting ("  Asha " →
  "Hello, Asha!").
- Very long name: input is limited to 50 characters; the greeting wraps rather than overflowing
  the page.
- Name contains symbols, accents or non-Latin script (e.g., "Zoë", "李雷", "<b>Bo</b>"): shown
  exactly as typed, as plain text, never interpreted as formatting.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The app MUST provide one clearly labelled text field for the visitor's name.
- **FR-002**: The app MUST show the greeting "Hello, {name}!" where {name} is the trimmed input.
- **FR-003**: The greeting MUST update as the visitor types, with no submit step.
- **FR-004**: When the trimmed input is empty, the app MUST show "Hello, there!".
- **FR-005**: The name field MUST accept at most 50 characters.
- **FR-006**: The name MUST be displayed as plain text exactly as entered (after trimming).
- **FR-007**: The app MUST provide a clear action that empties the field and restores the
  default greeting; it MUST be unavailable when the field is empty.
- **FR-008**: The field and clear action MUST be usable with the keyboard alone, and the
  greeting MUST be announced to screen-reader users when it changes.
- **FR-009**: The app MUST NOT store or send the name anywhere; reloading the page starts fresh.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A first-time visitor sees their personalised greeting within 5 seconds of opening
  the app, with no instructions.
- **SC-002**: The greeting reflects each keystroke with no noticeable delay (under 0.1 seconds).
- **SC-003**: 100% of the acceptance scenarios and edge cases above pass when checked by hand.
- **SC-004**: A keyboard-only user can enter a name and clear it without using a mouse.

## Assumptions

- Audience is workshop attendees using a modern desktop or mobile browser; no sign-in.
- English-only interface; the greeting wording is fixed and not configurable.
- Single page with no navigation, persistence, backend or analytics (scope kept minimal per the
  request for a "very small" app).
- The existing "Hello, Spec Kit!" starter content is replaced by the greeter.
