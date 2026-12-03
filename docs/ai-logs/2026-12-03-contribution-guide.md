# AI log: Contribution guide

- **Date:** 2026-12-03
- **Tool and model:** Claude Code, Claude Opus 5.5
- **Pull request:**
- **Design document:** n/a (documentation and process only, no code change)

## Prompts

### Prompt 1

```text
Add a contribution guide to this project. If this change is AI generated the prompts/conversation used to generate the code should also be commited. Any non trivial code change should be accompied by a design document (which discusses the benefits and tradeoffs amongst the different options).
```

## Responses and actions

### Prompt 1

1. Read the repository: `README.md`, `CMakeLists.txt`, `CMakePresets.json`, `tests/CMakeLists.txt`,
   `.clang-format`, `.gitignore`, `.gitattributes`, and the git log (to match the existing
   `[tag] Summary.` commit message style).
2. Created `CONTRIBUTING.md` covering setup, branching, coding standards (taken from
   `.clang-format` and the compiler flags in `CMakeLists.txt`), tests, commits and pull requests,
   when a design document is needed and what it contains, the AI-log requirement, and a
   review checklist.
3. Created `docs/design/TEMPLATE.md`, whose central section is "Options considered" with
   benefits and trade-offs for each option.
4. Created `docs/ai-logs/TEMPLATE.md` and this log. Logs are Markdown because `*.log` is git-ignored.
5. Linked the contribution guide from `README.md` and added `docs/` to its project layout.

## Human changes

None yet.
