@AGENTS.md

Run the checks with `bash scripts/check.sh`. It starts its own throwaway Postgres; the integration tests write fixtures, so they can't run against a real database.

The default branch is `claude/pfpa-platform-design-e1uz9o`, so open PRs against that one. A merge to `main` deploys the dossier app and migrates the production database. Leave both merges to Mugi.

Migrations have to work with the code that is still live, because the old version keeps serving until the deploy swaps. Add a new migration instead of editing one that has shipped.
