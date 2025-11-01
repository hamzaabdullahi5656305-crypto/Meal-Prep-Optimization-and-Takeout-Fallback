# Pull Request Details

This PR adds two Clarity contracts and project documentation on a dedicated development branch.

- fridge-aspiration-vs-reality-diff
  - Per-user storage of planned meal-prep items vs actual fridge items
  - Read-only summary of counts and delta
  - Simple, self-contained logic and clean types

- takeout-eta-regret-model
  - Heuristic scoring (hunger, ETA, budget) with thresholded recommendation
  - Decision logging with per-user counters
  - No cross-contract calls

Checks
- clarinet check passes for both contracts
- No traits or external calls

Notes
- Main branch retains initialization + README only; contracts live on development.
- Future work: expand tests in `tests/` and refine heuristics.
