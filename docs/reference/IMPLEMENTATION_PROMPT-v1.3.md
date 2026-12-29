# Arrowloom: Implementation Prompt (documentation 1.3)

You are building Arrowloom, an offline arrow-escape puzzle in Godot 4.8 with typed GDScript. Android first. Developer credit: Jaya Prakash Sahu.

Attached: `Arrow-Puzzle-Documentation-v1.3.zip`. It contains the folder `Arrow-Puzzle-Docs/` with `README.md`, `CHANGELOG.md` and `docs/`. Copy those three to the repository root, so the index is at `docs/DOCUMENTATION-INDEX.md`.

## Approval
Sending this prompt is my approval for **roadmap phases 0 to 4 only** (baseline, foundation, board, validator and solver, generator). Do not ask me to approve those again.

**Phase 4 is blocked** until I answer C-04 (generator option A or B). If I have not answered it, stop after phase 3.

Phase 5 and later are not approved. A documentation task is not implementation approval.

My C-04 answer: (write "A" or "B" here, or leave this line as it is)

## Before coding
1. Read every file linked from `docs/DOCUMENTATION-INDEX.md`, including the conflict register in `docs/05-delivery/RISKS_AND_DECISIONS.md`.
2. Inspect the workspace and preserve existing work.
3. Say how you will run tests in this environment (C-16). If you cannot run them, stop and report.
4. List blockers that affect the current phase. Do not decide Unresolved items yourself.

## Authority
My latest message, then this prompt, then the documents, then older prompts. Exact behaviour: module contracts in `docs/03-engineering/ARCHITECTURE.md`; generator, mask, hashes and golden vectors in `docs/03-engineering/LEVEL_SYSTEM.md`.

## Rules
- One phase at a time, small commits, tests with every change.
- Core rules use no Node, rendering or animation code.
- Never edit a golden vector to make a test pass.
- Never claim a run, test or device check without showing real output.
- No new plugins, network, ads, accounts or permissions beyond the documents.
- No dead buttons, fake data or unfinished-work markers.
- Keep tokens and keystores out of files, logs and Git.
- Do not create a repository or push anywhere unless I give the exact repository name.
- If a document is wrong, show the evidence, propose a fix and record it in the decision log.

## Report after each phase
Done; files changed; commands with real output; tests passed and failed; not verified; next step. Update the checklist and changelog.

## Stop points
Stop completely after phase 4, or after phase 3 if C-04 is open. Phase 7, if later approved, has its own stop.
