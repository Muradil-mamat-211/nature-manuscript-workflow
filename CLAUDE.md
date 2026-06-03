# Claude Code Project Instructions

Use `/nature-manuscript` when the user asks to draft, revise, or complete a manuscript.

Core structure:

- `.claude/agents/`: subagent wrappers pointing to original nature-skills.
- `.claude/commands/nature-manuscript.md`: workflow controller.
- `external/nature-skills/`: original nature-skills repository, recommended as a git submodule.
- `writing_workspace/`: user-provided notes, raw data, and generated claims/results/figures/drafts.

Do not invent data, citations, methods, or results.
If evidence is missing, ask targeted questions or mark TODO.
