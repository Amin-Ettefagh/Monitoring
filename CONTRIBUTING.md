# Contributing to MOLAB

Thanks for helping improve this Monitoring & Observability lab.

## Scope

- Prefer small, focused changes (one stack or one docs topic per PR).
- Do not bump pinned image tags without verifying compose start, health, and smoke tests.
- Do not commit real secrets, local `.env` files, or production credentials.
- Keep host ports in the documented lab ranges and bind to `127.0.0.1` unless there is a clear reason not to.

## Workflow

1. Fork or branch from the default branch.
2. Copy `.env.example` → `.env` locally; never commit `.env`.
3. Update both Persian and English docs when behavior or ports change:
   - `<tool>/docs/installation.md` and `<tool>/docs/installation.en.md`
   - `docs/fa/*` and `docs/en/*` as needed
   - `ACCESS.example.md` when URLs or lab defaults change
4. Run the stack’s `scripts/start.ps1` / `health-check.ps1` (or documented smoke) before opening a PR.
5. Open a PR describing what changed, how you tested, and any lab limitations.

## Documentation language

| Audience | Primary files |
|---|---|
| English (GitHub default) | `README.md`, `docs/en/*`, `*/docs/installation.en.md` |
| Persian | `README.fa.md`, `docs/fa/*`, `*/docs/installation.md` |

## Security

Lab defaults in `ACCESS.example.md` are placeholders. Call out clearly that passwords must be changed outside local lab use. The `sentry/` folder documents **GlitchTip** (Sentry-compatible), not official Sentry self-hosted.

## Questions

Use GitHub Issues on [Amin-Ettefagh/Monitoring](https://github.com/Amin-Ettefagh/Monitoring).
