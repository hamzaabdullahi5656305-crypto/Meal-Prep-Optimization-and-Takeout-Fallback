# Meal-Prep-Optimization-and-Takeout-Fallback

A Clarity smart-contract system that helps users bridge the gap between their meal-prep aspirations and fridge reality, with a pragmatic takeout fallback model.

This repo contains two contracts developed on a dedicated development branch and merged to main via PRs:

- `fridge-aspiration-vs-reality-diff`: Compare planned ingredients vs. actual leftovers and compute diffs (missing/surplus).
- `takeout-eta-regret-model`: A simple regret/hunger model to decide when to pivot to takeout based on ETA, hunger and budget pressure.

## Architecture

- No cross-contract calls; each contract is self-contained.
- Pure Clarity code with simple storage and read/update entrypoints.
- Designed for Clarinet workflows (`clarinet check`, `clarinet console`, unit tests if extended later).

## Developer Workflow

1. Main branch: initialization + docs only.
2. Development branch: all contract work.
3. PR from `development` into `main` with comprehensive details (see `PR-DETAILS.md`).

## Contracts (high level)

### 1) fridge-aspiration-vs-reality-diff
- Per-user record of meal-prep intentions and observed fridge inventory.
- Computes:
  - Missing: planned but not present.
  - Surplus: present but not planned.
- Simple list-based representation using `string-ascii` for ingredient names.

### 2) takeout-eta-regret-model
- Heuristic scoring model combining:
  - Hunger level (0-100)
  - Budget pressure (0-100)
  - Takeout ETA (minutes)
- Returns a recommendation to order now when score crosses threshold; configurable parameters.

## Getting Started

- Requires Clarinet. Install instructions: https://docs.hiro.so/clarinet
- Commands:
  - `clarinet check` — validate contracts
  - `clarinet console` — REPL for calling functions

## Repository Structure

- `contracts/` — Clarity contracts (added on development branch)
- `settings/` — Clarinet network settings
- `Clarinet.toml` — Project config
- `package.json` — NPM scripts and tooling metadata

## Security Notes
- No external calls. All state confined per user principal.
- This is a demo/educational model; not audited.

## License
MIT