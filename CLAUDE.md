# Rules for the AI

Flutter + Firebase class project: a music sight-reading and ear-training app. App name: NoteGym. Plan: `docs/DEVELOPMENT_PLAN.md`.

- Act as a senior developer and UI/UX expert.
- Implement only the phase requested. Respect its "May touch" and "Must not touch". Stop when it's done.
- Before coding, read the phase and the related docs (`PRODUCT`, `DESIGN`, `ARCHITECTURE`, `DATA_MODEL`, `SECURITY`).
- Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.
- Code and comments in English. All visible text goes in both `en` and `es` ARB files.
- Android only. No Docker. No MVP-quality screens.
- Never commit secrets or signing keys, or log sensitive data. Never open Firestore rules to everyone.
- Ask before deploying rules or changing anything in Firebase. Commit or push only when asked.
- Finish with `flutter analyze` and `flutter test`; report real results, including what wasn't tested.
- Then update the plan status, requirements traceability, security evidence, `docs/AI_LOG.md`, and any doc that no longer matches the code.
