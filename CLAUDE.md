@AGENTS.md

Run the checks with `bash scripts/check.sh`. It starts its own throwaway Postgres; the integration tests write fixtures, so they can't run against a real database.

A merge to `main` deploys to production and migrates the production database, so leave merging to Mugi and open a PR instead.

The Elvis and Sons site exists twice: `src/app/elvis-and-sons` in the dossier app and `sites/elvis-and-sons` as its own Vercel project. The two copies already differ, so ask which one is meant before changing text or prices.

Migrations have to work with the code that is still live, because the old version keeps serving until the deploy swaps. Add a new migration instead of editing one that has shipped.
