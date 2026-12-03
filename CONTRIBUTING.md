# Contributing to CoreLM

Thanks for helping out. This guide covers how to set up, what a good change looks like, and the
two project rules that go beyond the usual: **AI-generated changes must include their prompts**, and
**non-trivial changes need a design document**.

## Contents

1. [Getting set up](#1-getting-set-up)
2. [Making a change](#2-making-a-change)
3. [Coding standards](#3-coding-standards)
4. [Tests](#4-tests)
5. [Commits and pull requests](#5-commits-and-pull-requests)
6. [Design documents](#6-design-documents)
7. [AI-generated changes](#7-ai-generated-changes)
8. [Review checklist](#8-review-checklist)

---

## 1. Getting set up

Follow the [README](README.md). Everything builds and runs inside the Docker container, so the only
tools you need on your machine are Docker and Git. Check that `./run.sh` prints `Hello, World!` and
that `docker compose exec dev ctest --preset debug` passes before you start.

## 2. Making a change

1. Create a branch from `main`. Don't commit to `main` directly.

   ```sh
   git switch -c <short-topic-name>
   ```

2. Decide whether the change is **trivial** or **non-trivial** (see [Design documents](#6-design-documents)).
   For a non-trivial change, write the design document first and get feedback on it before writing
   much code. It's far cheaper to change a plan than a finished implementation.
3. Make the change, with tests.
4. Format, build, and test (see below).
5. Open a pull request against `main`.

## 3. Coding standards

- **Language:** C++20. Compiler extensions are off (`CMAKE_CXX_EXTENSIONS OFF`); write portable code.
- **Formatting:** `clang-format` with the repository's [`.clang-format`](.clang-format) (Google style,
  100-column limit). Format before committing:

  ```sh
  docker compose exec dev bash -c 'clang-format -i src/*.cpp include/corelm/*.hpp tests/*.cpp'
  ```

- **Warnings:** code is built with `-Wall -Wextra -Wpedantic`. Don't introduce new warnings.
- **Layout:** public headers go in `include/corelm/`, sources in `src/`, tests in `tests/`.
  Everything public lives in the `corelm` namespace.
- **Line endings:** LF everywhere (enforced by [`.gitattributes`](.gitattributes)).
- **Dependencies:** adding a third-party dependency is always a non-trivial change and needs a
  design document.

## 4. Tests

- Every bug fix comes with a test that fails without the fix.
- Every new feature comes with tests for its behaviour, including edge cases and error paths.
- Tests use [GoogleTest](https://github.com/google/googletest) and live in `tests/`. Add new test
  files to `tests/CMakeLists.txt`.
- Run the whole suite before you push, in both configurations if your change touches anything
  performance- or optimization-sensitive:

  ```sh
  docker compose exec dev cmake --build --preset debug
  docker compose exec dev ctest --preset debug
  ```

## 5. Commits and pull requests

### Commit messages

Follow the existing style: a short tag in square brackets naming the area or kind of change, then a
one-line summary in the imperative. Add a body when the *why* isn't obvious.

```
[greeting] Add localized greetings.

The CLI needed to greet users in their own language. Greetings are looked up
from a static table; see docs/design/0002-localized-greetings.md.

Design: docs/design/0002-localized-greetings.md
AI-Log: docs/ai-logs/2026-12-03-localized-greetings.md
```

Use the `Design:` and `AI-Log:` trailers whenever the change has a design document or AI log, so
the history links back to them.

Keep commits focused: one logical change per commit. Don't mix reformatting of untouched code with
functional changes.

### Pull requests

A pull request description should say:

- **What** changed and **why**.
- **How it was tested.**
- A link to the **design document**, or one line explaining why the change is trivial.
- Whether the change is **AI-generated** (fully or partly), with a link to the **AI log**.

Pull requests need at least one approving review before merging. Reviewers may ask for a design
document if they think a change is non-trivial.

## 6. Design documents

### When you need one

Any **non-trivial** change needs a design document. A change is non-trivial if it does **any** of the following:

- adds or changes a public API (anything in `include/corelm/`),
- adds a dependency, or changes the build system, toolchain, or `Dockerfile` in a meaningful way,
- introduces a new module, subsystem, file format, or data structure that other code will rely on,
- affects performance, memory use, numerical behaviour, or concurrency,
- has more than one reasonable way to do it, and the choice matters,
- is large: as a rough guide, more than ~200 lines of non-test code.

**Trivial** changes don't need one: typo and documentation fixes, formatting, renaming locals, small
self-contained bug fixes with a test, and test-only additions. If you're unsure, write a short one;
a one-page design document is fine.

### What it contains

Copy [`docs/design/TEMPLATE.md`](docs/design/TEMPLATE.md) to `docs/design/NNNN-short-title.md`, where
`NNNN` is the next free number. The core of every design document is the **options considered**
section: at least two real alternatives (doing nothing counts when it's plausible), each with its
**benefits and trade-offs**, and a clear statement of which one was chosen and why.

The design document is committed in the same pull request as the code (or in an earlier one, if it was
reviewed first). If the implementation ends up departing from the design, update the document so it
describes what was actually built.

## 7. AI-generated changes

If an AI tool (Claude, Copilot, ChatGPT, Cursor, etc.) wrote any part of a change beyond trivial
autocompletion, the **prompts or conversation used to produce it must be committed** with the
change. This lets reviewers see what was asked for, what context the tool had, and where its output
was corrected by a person.

### How

1. Create `docs/ai-logs/YYYY-MM-DD-short-title.md` (use [`docs/ai-logs/TEMPLATE.md`](docs/ai-logs/TEMPLATE.md)).
2. Record:
   - the **tool and model** used (e.g. "Claude Code, Claude Opus 5.5"),
   - **every prompt** you gave, verbatim and in order,
   - a summary of the tool's responses and actions (or the full transcript if you can export it),
   - what **you changed by hand** afterwards and anything you rejected from the AI's output.
3. Commit the log in the same pull request as the code, and add the `AI-Log:` trailer to the commit.

You are responsible for AI-generated code exactly as if you had written it yourself: you must
understand it, test it, and be able to explain it in review. AI-generated non-trivial changes still
need a design document; the AI may help draft it, but a person must review and own its conclusions.

### Before committing a log

Logs are public in the repository history. **Remove secrets, API keys, tokens, passwords, personal
data (including names and email addresses), and any proprietary or third-party content you aren't
allowed to share.** Mark each removal with `[REDACTED]`. Logs don't need an author field: git
already records who committed them.

## 8. Review checklist

Before requesting review, check that:

- [ ] the branch is up to date with `main`,
- [ ] the code is formatted with `clang-format`,
- [ ] it builds without new warnings,
- [ ] `ctest` passes, and new behaviour is tested,
- [ ] a design document is included (or the PR says why the change is trivial),
- [ ] the AI log is included, if any part was AI-generated,
- [ ] the README is updated if setup, commands, or project layout changed.
