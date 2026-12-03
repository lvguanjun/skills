---
name: implement-with
description: Hand off the current discussion to a fresh implementer subagent, optionally running a specified model.
argument-hint: "[model] [extra instructions]"
disable-model-invocation: true
---

# Implement With

Delegate the work discussed in this conversation to a fresh implementer subagent, optionally overriding the model.

## Steps

1. **Resolve the model.** If the user specified a model, match it against the models available to your subagent tool (accepting exact IDs or unambiguous shorthands) and ask before proceeding if it is ambiguous or unknown. If no model was specified, omit the model override so the subagent inherits the current model. Carry over any extra instructions or effort preferences the user gave.

2. **Write the handoff.** Summarize the decided work into a markdown file in `$TMPDIR` (else `/tmp`), outside the workspace. Capture what the implementer needs to act on:
   - Goal and decided behaviour
   - Acceptance criteria and out-of-scope boundaries
   - Agreed interfaces, data contracts, or testing seams (include only what was actually discussed)
   - Context pointers (paths or URLs) to relevant repo artifacts (`GLOSSARY.md`, ADRs, prototypes, commits) rather than duplicating their contents

   Redact any sensitive values (keys, tokens, passwords, PII).

3. **Run the implementer subagent.** Start a single implementer subagent with a fresh context window (applying the resolved model override, if any). Pass the handoff file path as its spec along with any extra user instructions, and instruct it to:
   - Read the handoff and any referenced repo artifacts before editing
   - Invoke `mattpocock-skills:tdd` where possible (at pre-agreed seams if any were specified)
   - Run typechecking and targeted tests regularly, and the full test/verification suite once at the end
   - Invoke `mattpocock-skills:code-review` to review its changes, and fix issues raised before finishing
   - Commit the work to the current branch (unless the user's extra instructions override this)

4. **Report.** Once the subagent finishes, clean up the subagent if your harness requires it and report the handoff path, changed files, verification and review summary, and commit SHA (or blockers if it did not complete).
