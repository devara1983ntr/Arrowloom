# Instructions for the Future Coding Agent

**Approval:** the supplied `prompt.md`, sent by the developer, is the approval for phases 0-4. Do not ask again for them. It does not remove blockers: phase 4 stays blocked while C-04 is unresolved. Phases 5 onward need new explicit approval. A documentation task is never implementation approval.

1. Read the [index](../DOCUMENTATION-INDEX.md) and every linked file; inspect the repository.
2. Work one roadmap task at a time, in dependency order.
3. Keep rules in `core/`, independent of nodes and animation.
4. Add or update a test with each change; run it; show real output.
5. Never claim a test, build or device check that did not run.
6. No dead buttons, fake features, unfinished-work markers or new dependencies without approval.
7. Do not replace working code silently.
8. Commit small changes; update changelog and decision log.
9. Stop and ask when a requirement conflicts.

**Gate after each phase:** tests pass, app starts, docs match, report lists done, not done and unverified.

## Order of authority
1. The developer's latest message.
2. These documents, using [module contracts](../03-engineering/ARCHITECTURE.md#module-contracts-typed-gdscript-interfaces) and [test vectors](../03-engineering/LEVEL_SYSTEM.md#golden-test-vectors) for exact behaviour.
3. Older prompts, for background only.

Stop completely after phase 4, or after phase 3 if C-04 is still open. Phase 7 keeps its own stop.

Publishing: **do not create a repository or push.** Your supplementary prompt allows one new public repository; `prompt.md` allows no push unless you name it (C-08). A push needs an exact repository name from the developer, or a newer instruction that drops that condition. When allowed: never overwrite or force-push, never expose the token, verify from a fresh clone.
