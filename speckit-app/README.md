# speckit-app

Minimal React + TypeScript app (Vite) initialized with [Spec Kit](https://github.com/github/spec-kit) using the Claude integration. It is a small greeter: type your name and it says hello (spec in `specs/001-greeter/`).

```sh
npm install
npm run dev       # start dev server
npm run build     # type-check + production build
npm run lint      # oxlint
npm test          # unit tests (Vitest)
```

Spec Kit files live in `.specify/` and the agent skills in `.claude/skills/`. Open Claude Code in this folder and start with `/speckit-constitution`, then `/speckit-specify`, `/speckit-plan`, `/speckit-tasks`, `/speckit-implement`.
