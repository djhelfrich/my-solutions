# Agent repo pattern

A repeatable repo layout for AI agent solutions in any language. Template: `~/Repos/sandboxes/agent-template/`. Spec: `specs/e9093fa2-agent-repo-pattern.md`.

## Principle

The model proposes actions. The app validates, executes and audits them. The layout makes that boundary visible: tools are scoped, rules are data, every action leaves an audit entry.

Same across languages: folder names, file formats, the Makefile verbs, CI. Different per language: `src/` code and one `starter.mk`.

## Layout

```
agent-template/
├── README.md              problem, what the agent does, architecture, roadmap
├── AGENTS.md              rules for coding agents working in the repo
├── LICENSE, .gitignore
├── Makefile               verbs: setup lint test eval run (includes starter.mk)
├── .github/workflows/ci.yml   runs only `make lint`
├── docs/
│   ├── architecture.md
│   └── adr/0000-template.md
├── prompts/               prompt text files (never inline in code)
├── policies/              rules as data (YAML)
├── evals/
│   ├── datasets/          JSONL cases
│   └── rubric.md
├── config/                .env.example, settings
├── src/
│   ├── agents/            one file per role
│   ├── tools/             scoped tools, registered explicitly
│   ├── mcp/               MCP server/client wiring
│   ├── providers/         LLM provider interface and implementations
│   ├── policy/            engine that evaluates policies/ deterministically
│   └── audit/             append-only audit log writer
├── tests/{unit,integration}/
└── starters/ts-bun/       language starter (not copied into instances)
```

## Rules per folder

| Folder | Rule |
|---|---|
| `src/agents/` | Role = prompt reference + model config + tool allowlist. No rule logic |
| `src/tools/` | Least privilege. The agent sees only registered tools |
| `src/mcp/` | Integration boundary. Access, validation and permissions still enforced by the app |
| `src/providers/` | One interface; implementations swap (Ollama for dev, Claude for main runs and evals) |
| `src/policy/` + `policies/` | Rules decide, the LLM classifies and explains. Every rule gets an eval case |
| `src/audit/` | Every blocked, approved or executed action is recorded |
| `prompts/` | Versioned text. Minimize: delete a sentence, re-run evals |
| `evals/` | Run on the main model. Add a safety case per new tool |
| `config/` | No secrets in the repo |
| `docs/adr/` | One ADR per decision that shapes the build |

## Makefile contract

Verbs: `setup`, `lint`, `test`, `eval`, `run`. CI and docs use only these. The root `Makefile` does `-include starter.mk`; with no starter it prints help and exits 1 with "No starter installed". `lint` and `test` depend on `setup` in a starter so CI needs only `make lint`.

## Add a language starter

1. Create `starters/<lang>/` containing `starter.mk` (recipes for the five verbs), the dependency and lint config, one source file under `src/`, and one test under `tests/unit/`.
2. In `ci.yml`, keep only the toolchain line for the language.
3. Check: copy template plus starter to a scratch folder, run `make setup lint test`.

## Start a new project

Copy the template without `starters/`, copy the chosen starter to the root, then `git init`. Commands: `cheat-sheets/terminal-cmds.md`.

## Opt-in modules (not in the template)

Add a folder only when the need is real, with an ADR.

- `src/middleware/`: token budgets, tracing, cost and latency, rate limits.
- `src/memory/`: when state across runs is needed.
- `src/workflows/`: when more than one agent coordinates.
- `deploy/`: Docker, Kubernetes, Terraform, at the deploy task.
- `auth/`: when there are real users.

## Instances

- Governance Request-Triage Agent (v2): `~/Repos/sandboxes/porfolio/`, TypeScript on Bun.
