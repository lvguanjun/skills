---
name: implement-with
description: Implement a ticket or the current discussion via fresh subagents, optionally on a specified model.
argument-hint: "[model] [ticket] [extra instructions]"
disable-model-invocation: true
---

# Implement With

Delegate implementation and two-axis review to fresh subagents on the current branch, optionally overriding the model, while keeping this host session as the depth-1 orchestrator and open for follow-up discussion.

## Steps

1. **Parse arguments.** `model` and `ticket` are optional and accepted in any order; treat remaining text as extra instructions (including separate review-model, effort, commit, or ticket-update overrides).
   - **Models**: match any requested model against models available to your subagent tool (exact IDs or unambiguous shorthands); ask before proceeding if ambiguous or unknown.
     - By default, the review model matches the implementation model: a specified model applies to implementation, review, and review-fix subagents; when omitted, all subagents inherit the current model.
     - If extra instructions specify a different review model (or explicitly request the current model for review), apply that override only to the `code-review` subagents (omitting the model override when the current model is requested).
   - **Mode**: if one ticket (or a small group of tightly related tickets) is referenced, run **Ticket mode**; otherwise run **Discussion mode**. Ask before proceeding if an argument cannot be unambiguously classified.

2. **Prepare the input.** Produce the **input pointer(s)** for the subagent:
   - **Ticket mode**: resolve each reference in this host session before spawning the subagent.
     - Explicit local file paths (ticket or spec) and full issue URLs work directly even without `docs/agents/issue-tracker.md`; verify they exist and fetch only the title/header or issue metadata, leaving the full body for the subagent.
     - Bare references (`#42`, `01`, etc.) resolve their metadata and title through `docs/agents/issue-tracker.md`; if that file is absent, ask the user for the exact path or URL (or suggest `/setup-matt-pocock-skills`).
     - Stop and ask if any reference is ambiguous or points to a directory rather than specific ticket(s).
     - State each resolved canonical pointer and title, and pass only those pointers plus any explicit extra instructions (with no handoff file or host-session summary) so the subagent starts in a clean window.
   - **Discussion mode**: write a handoff markdown file in `$TMPDIR` (else `/tmp`), outside the workspace, capturing the decided work:
     - Goal and decided behaviour
     - Acceptance criteria and out-of-scope boundaries
     - Agreed interfaces, data contracts, or testing seams (include only what was actually discussed)
     - Context pointers (paths or URLs) to relevant repo artifacts (`GLOSSARY.md`, ADRs, prototypes, commits) rather than duplicating their contents
     - Redact any sensitive values (keys, tokens, passwords, PII).

3. **Run the implementer subagent.** Capture the current `HEAD` commit SHA as the review fixed point. Start one fresh implementer subagent (applying the resolved implementation model override, if any). Pass the **input pointer(s)** and any extra instructions, and instruct it to:
   - Read the **input pointer(s)** and any referenced repo artifacts before editing; implement the decided work as specified without reopening the plan.
   - Invoke `mattpocock-skills:tdd` where possible (at pre-agreed seams if specified).
   - Run typechecking and targeted tests regularly, and the full test/verification suite once at the end.
   - Commit the work to the current branch (citing any ticket reference in the commit message), unless extra instructions override committing.
   - Leave any ticket status and acceptance checkboxes untouched unless extra instructions explicitly request updating them.

   Clean up the implementer subagent if your harness requires it.

4. **Review and fix from this host session.** If the implementer stopped on a blocker with nothing ready to review, skip to Step 5. Otherwise:
   - Invoke `mattpocock-skills:code-review` from this host session with the fixed-point SHA and **input pointer(s)** as the spec source, applying the resolved review model override (if any) to both parallel review subagents.
   - If `code-review` surfaces actionable findings, start one fresh implementer subagent (applying the resolved implementation model override, if any) with the **input pointer(s)** and both review reports, and instruct it to fix those findings, re-run the full verification suite, and commit the review fixes on top (unless extra instructions override committing). Clean up that subagent if your harness requires it.
   - If `code-review` reports no actionable findings, skip the fix pass.

5. **Report.** Report concisely so the user can review or question the implementation in this host session:
   - **Input pointer(s)** (with resolved title(s) for tickets) and model(s) used when overridden
   - Changed files, brief implementation summary, and key tradeoffs
   - Verification and two-axis `code-review` (Standards / Spec) summary
   - Commit SHA(s) (implementation commit and any review-fix commit), or blockers if incomplete
