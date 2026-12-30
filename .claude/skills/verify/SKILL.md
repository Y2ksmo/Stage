---
name: verify
description: Run the app and check a change the way a visitor would, before committing.
---

1. Run `bash scripts/check.sh`. It starts its own throwaway database.
2. Start the part that changed: `npm run dev` for the dossier app, or `npm --prefix sites/elvis-and-sons run dev` for the Elvis site. Give the dossier app a local throwaway database, because the pages read real rows.
3. Go through the changed page or route, at phone width too.
4. Try something that should fail: an empty form, a wrong login code, an id that doesn't exist.
5. Show the output or a screenshot, and say what you could not check.
