# UI Contract: Greeter

The app exposes no API. Its only interface is the page below, with one internal module
contract used by tests.

## Page elements

| Element | Accessible role / name | Behavior |
|---------|------------------------|----------|
| Name field | textbox, label "Your name" | Max 50 characters; placeholder invites entry (e.g. "Type your name"); focusable by Tab |
| Greeting | status (polite live region) | Text from `formatGreeting(name)`; updates on every change; plain text only |
| Clear button | button, name "Clear" | Disabled when trimmed name is empty; on activate empties field, restores default greeting, focuses the field |

Tab order: name field → clear button.

## Module contract: `src/greeting.ts`

```ts
export const NAME_MAX_LENGTH: 50
export function formatGreeting(name: string): string
```

- Returns `Hello, there!` when `name.trim()` is empty.
- Otherwise returns `Hello, ${name.trim()}!`.
- Pure: no side effects, same input always gives the same output.

See [data-model.md](../data-model.md) for the input/output table.
