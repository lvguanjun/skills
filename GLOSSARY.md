# Skills Workspace

Personal agent skills repository extending `mattpocock-skills` with custom architecture and model-delegated implementation workflows.

## Language

**Host Session**:
The interactive conversation with the user that delegates implementation to an **Implementer Subagent** and remains open for follow-up discussion.
_Avoid_: parent thread, main chat

**Ticket**:
A persisted, self-contained unit of work—such as an issue-tracker item or a local spec or task document—that serves as the source of truth for a run.
_Avoid_: task prompt, inline note

**Handoff**:
A temporary transfer document capturing decided work from the **Host Session** when no **Ticket** is passed.
_Avoid_: spec, prompt dump

**Implementer Subagent**:
An isolated subagent started in a fresh context window, optionally running a user-specified model, to execute an implementation or review-fix pass.
_Avoid_: worker, background agent
