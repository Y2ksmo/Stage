@AGENTS.md

Run the checks with `bash scripts/check.sh`. It starts its own throwaway Postgres; the integration tests write fixtures, so they can't run against a real database.

The default branch is `claude/pfpa-platform-design-e1uz9o`, so open PRs against that one. Merging there deploys the Elvis site when `sites/elvis-and-sons` changed. A merge to `main` deploys the dossier app and migrates the production database. Leave both merges to Mugi.

The Elvis and Sons site exists twice: `src/app/elvis-and-sons` in the dossier app and `sites/elvis-and-sons` as its own Vercel project. The two copies already differ, so ask which one is meant before changing text or prices.

Migrations have to work with the code that is still live, because the old version keeps serving until the deploy swaps. Add a new migration instead of editing one that has shipped.
