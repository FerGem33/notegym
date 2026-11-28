# AI log

Record of how the project is built with AI (requirement: IA 100%). Tool: Claude Code, model Claude Sonnet 5.5. Add an entry per phase: date, exact prompt, what changed, checks and their results, and any corrections. Never include passwords, keys or personal data.

## 2026-11-28 — Project context and idea

- **Prompt (summarized):** a pasted project context with the assignment, the professor's recommendations, the mandatory opener prompt (quoted in [Requirements](REQUIREMENTS.md)), the music practice idea, technical notes, a phased plan, an OWASP checklist and open questions. The opener was part of that document; it has not yet been sent on its own.
- **Result:** the AI inspected the project and asked about identity, language, social scope and deadline.
- **Answers:** images of the three concepts first; English and Spanish, switchable; friends and leaderboard; within 1 week.
- **Output:** concept mockups in `design/concepts/`, drawn by a temporary script (they are not app code).
- **Correction:** the first render had misaligned clef symbols; fixed before delivery.

## 2026-11-28 — Style choice

- **Prompt:** "A. But I dont like the name Clef, lets leave the name pending"
- **Result:** style A recorded; name left pending; some name ideas suggested, none chosen.

## 2026-11-28 — Phase 0: documentation

- **Prompt:** "Before that, document well the project and write a deloping plan for all phases"
- **Process:** plan mode. The AI checked the code, tools, package versions and Firebase project (read-only), asked the documentation language (answer: English), and the plan was approved.
- **Changed:** `README.md`, `CLAUDE.md`, `docs/`; local Git repository.
- **Not changed:** app code, dependencies, Android and Firebase settings. The app was not built or tested.
