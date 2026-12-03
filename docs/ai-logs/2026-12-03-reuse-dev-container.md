# AI log: Reuse the existing dev container in run.sh

- **Date:** 2026-12-03
- **Tool and model:** Claude Code, Claude Opus 5.5
- **Pull request:**
- **Design document:** n/a (trivial change: small self-contained fix to a helper script)

> Remove secrets, keys, tokens, personal data (including names and email addresses) and anything
> you may not share. Mark removals with `[REDACTED]`.

## Prompts

### Prompt 1

```text
Update the run script to use the existing container instead of creating a new container on every run.
```

## Responses and actions

- Edited `run.sh`: instead of always running `docker compose up -d --build`, it now looks up the
  `dev` container with `docker compose ps -a -q dev` and:
  - uses it as-is if it is running,
  - runs `docker compose start dev` if it exists but is stopped,
  - runs `docker compose up -d --build` only if there is no container or `.env` was just rewritten
    (the image bakes in the host user and group IDs, so it must be rebuilt then).
- Updated the "quick way" section of `README.md` to describe this, and to say that a `Dockerfile`
  change needs a manual `docker compose up -d --build`.
- Tested all three cases (running, stopped, removed with `docker compose down`); each printed
  `Hello, World!`.

## Human changes

