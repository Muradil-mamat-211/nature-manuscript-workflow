# Nature Manuscript Workflow

Use this command when the user wants to draft, revise, or complete a scientific manuscript using the local `nature-skills` repository.

This command is a workflow controller. It coordinates multiple Claude Code subagents, updates files in `writing_workspace/`, and iterates over the manuscript until the draft becomes evidence-grounded, figure-aware, citation-aware, and reviewer-checked.

Local nature-skills repository:

`D:\skills_demo_manuscripts\external\nature-skills`

Project workspace for manuscript materials:

`D:\skills_demo_manuscripts\writing_workspace`

Available subagents:

- `nature-writing`
- `nature-academic-search`
- `nature-citation`
- `nature-figure`
- `nature-polishing`
- `nature-reviewer`
- `nature-data`

Do not use `nature-response` in this first-draft workflow. `nature-response` is only for reviewer/editor response letters after external review comments exist.

---

## Core principle

User provides facts and raw materials; agents generate structure, drafts, plans, figures, and revision artifacts.

The workflow is iterative. Many files in `writing_workspace/` may start rough or empty. The agent should progressively update them, then re-read the updated files before moving to the next stage.

Do not write polished manuscript prose before the scientific argument is stable.

Do not invent:

- experimental results
- methods
- datasets
- numbers
- references
- figures
- tables
- claims of novelty
- reviewer comments

If evidence is missing, ask targeted questions or mark `TODO`.

---

## Workspace files

Before doing any work, inspect:

`D:\skills_demo_manuscripts\writing_workspace`

Expected files and folders:

- `notes.md`
- `claims.md`
- `results.md`
- `figure_plan.md`
- `references.md`
- `data/raw/`
- `data/processed/`
- `data/source_data/`
- `figures/`
- `drafts/`
- `outputs/`

At minimum, the user should provide:

1. `writing_workspace/notes.md`
   - topic
   - research question
   - background gap
   - method/system overview
   - key results or preliminary facts
   - desired output

2. `writing_workspace/data/raw/`
   - original data, logs, spreadsheets, model outputs, benchmark results, or existing figures/tables if available

Other files may be rough, partial, or empty. The agent may update them during the workflow.

---

## Important file-update rule

Whenever the agent generates an improved version of a workspace file, it should either:

1. write the updated content directly to the file if allowed by the user and tool permissions, or
2. clearly output a replacement block and say which file it should replace.

After updating any of the following files, the agent must re-read the updated file before later stages use it:

- `claims.md`
- `results.md`
- `figure_plan.md`
- `references.md`
- files under `data/processed/`
- generated draft files under `drafts/`

The current version on disk is always the source of truth.

---

## Stage 1 — Intake and material audit

Before calling specialized subagents, inspect the workspace and report:

- files found
- files missing
- whether `notes.md` has enough information
- whether `data/raw/` contains usable data
- whether a full draft is possible now
- shortest question list needed to proceed

If essential information is missing, ask targeted questions before drafting.

Do not produce a full draft at this stage.

---

## Stage 2 — Build or update the claim-evidence map

Use `nature-writing`.

The `nature-writing` subagent must first read:

`D:\skills_demo_manuscripts\external\nature-skills\skills\nature-writing\SKILL.md`

Then inspect:

- `writing_workspace/notes.md`
- `writing_workspace/claims.md`
- `writing_workspace/results.md`
- available files under `writing_workspace/data/raw/`

Task:

Transform the user's rough ideas into a structured claim-evidence map.

If `claims.md` contains rough bullet points, incomplete notes, or TODO items, rewrite it into a table with:

- Claim ID
- Claim
- Evidence
- Related file / figure / table
- Status: supported / needs evidence / inferred
- Action needed

Write or propose the updated content back to:

`writing_workspace/claims.md`

After updating `claims.md`, re-read it and treat the updated file as the source of truth.

Later stages must use the updated `claims.md`:

- `nature-writing` uses it to draft Abstract, Introduction, Results, and Discussion.
- `nature-citation` uses it to decide which claims need references.
- `nature-figure` uses it to decide which claims need figures or tables.
- `nature-reviewer` uses it to check overclaiming and unsupported claims.

Do not draft the manuscript from the old rough claims if an updated `claims.md` has been produced.

---

## Stage 3 — Organize results and update results.md

Use `nature-writing` plus local data inspection.

Inspect:

- `writing_workspace/notes.md`
- updated `writing_workspace/claims.md`
- `writing_workspace/results.md`
- `writing_workspace/data/raw/`
- `writing_workspace/data/processed/`

Task:

Turn raw observations and available numbers into paper-ready result statements.

The agent should update or propose updates to:

`writing_workspace/results.md`

The updated `results.md` should include:

- result statements
- key numbers
- which claim each result supports
- which figure/table can show the result
- missing numeric evidence
- TODO items where evidence is insufficient

If raw data can be summarized, create processed tables under:

`writing_workspace/data/processed/`

Do not modify raw data.

After updating `results.md` or `data/processed/`, re-read the updated files.

---

## Stage 4 — Update the figure and table plan

Use `nature-figure`.

The `nature-figure` subagent must first read:

`D:\skills_demo_manuscripts\external\nature-skills\skills\nature-figure\SKILL.md`

Then inspect:

- updated `writing_workspace/claims.md`
- updated `writing_workspace/results.md`
- `writing_workspace/figure_plan.md`
- `writing_workspace/data/raw/`
- `writing_workspace/data/processed/`

Task:

Create or update a figure/table plan that maps visual elements to scientific claims.

Update or propose updates to:

`writing_workspace/figure_plan.md`

Each figure/table plan should include:

- figure/table number
- scientific claim supported
- evidence source
- data file path
- panel list
- expected plot/table type
- required statistics
- output files
- current status

For numerical figures, use data from `data/raw/` or `data/processed/`. If processed data are missing but can be derived from raw data, create them.

Save generated figure scripts and outputs under:

`writing_workspace/figures/`

Save final figure source data under:

`writing_workspace/data/source_data/`

For tables, save table drafts under:

`writing_workspace/figures/tables/`

Do not invent table values. If values are missing, create TODO cells.

After updating `figure_plan.md`, re-read it.

---

## Stage 5 — Literature search and citation planning

Use `nature-academic-search` for broad literature mapping.

Use `nature-citation` for claim-level citation planning.

The relevant subagent must first read its own SKILL.md from:

`D:\skills_demo_manuscripts\external\nature-skills\skills\`

Then inspect:

- updated `writing_workspace/claims.md`
- updated `writing_workspace/results.md`
- `writing_workspace/references.md`
- current draft files if any

Task:

Create or update citation needs.

Update or propose updates to:

`writing_workspace/references.md`

The updated `references.md` should include:

- known references or user-provided papers
- claims that need citations
- reference type needed for each claim
- search queries
- candidate references if verified
- verification status
- unresolved citation gaps

If external search is unavailable, do not pretend references were verified. Instead, output manual search queries and mark items as `need search` or `need verification`.

Never invent authors, titles, years, journals, DOIs, or arXiv IDs.

After updating `references.md`, re-read it.

---

## Stage 6 — First manuscript draft

Use `nature-writing`.

Before drafting, re-read the current versions of:

- `writing_workspace/notes.md`
- `writing_workspace/claims.md`
- `writing_workspace/results.md`
- `writing_workspace/figure_plan.md`
- `writing_workspace/references.md`

Only draft from the updated files.

For a full small manuscript draft, produce drafts in this order:

1. Title candidates
2. Abstract
3. Introduction
4. Results / Main findings
5. Methods summary if enough method details exist
6. Discussion
7. Limitations
8. Data/code availability placeholder if needed
9. Figure/table legends or placeholders
10. References-needed list

Save or propose saving draft versions under:

`writing_workspace/drafts/`

Recommended draft filenames:

- `title_candidates.md`
- `abstract_v1.md`
- `introduction_v1.md`
- `results_v1.md`
- `discussion_v1.md`
- `full_draft_v1.md`

For each section, output:

- draft prose
- section outline
- claims used
- evidence used
- assumptions
- missing inputs
- next revision action

Do not include unsupported claims as if they were proven. Mark them as TODO or move them to limitations/future work.

---

## Stage 7 — Reviewer audit

Use `nature-reviewer`.

The `nature-reviewer` subagent must first read:

`D:\skills_demo_manuscripts\external\nature-skills\skills\nature-reviewer\SKILL.md`

Then inspect:

- updated `claims.md`
- updated `results.md`
- updated `figure_plan.md`
- updated `references.md`
- latest draft under `drafts/`

Task:

Act as a reviewer and identify problems in the draft.

The reviewer should check:

- novelty and significance
- claim-evidence alignment
- unsupported claims
- overclaiming
- missing citations
- figure-text mismatch
- missing controls or missing experiments
- methods clarity
- result interpretation
- logical flow

Save or propose saving reviewer outputs under:

`writing_workspace/outputs/reviewer_comments.md`

The reviewer output must include:

- major concerns
- minor concerns
- claim-level problems
- figure/table problems
- citation gaps
- recommended revisions
- priority order

---

## Stage 8 — Revision planning and iterative update

After reviewer audit, do not stop at comments.

Use the reviewer comments to create a concrete revision plan.

Save or propose saving:

`writing_workspace/outputs/revision_plan.md`

The revision plan should map reviewer concerns to actions:

| Reviewer concern | Required action | File to update | Responsible subagent | Priority |
|---|---|---|---|---|

Then perform revisions by calling the right subagent:

- If a claim is unsupported or overextended:
  - update `claims.md`
  - revise affected draft sections with `nature-writing`

- If result interpretation is weak:
  - update `results.md`
  - revise Results/Discussion with `nature-writing`

- If a figure does not support the claim:
  - update `figure_plan.md`
  - use `nature-figure`

- If citation is missing:
  - update `references.md`
  - use `nature-academic-search` or `nature-citation`

- If language is unclear but evidence is stable:
  - use `nature-polishing`

After any file is updated, re-read the updated file before revising downstream draft text.

This means the workflow can loop:

`claims.md → results.md → figure_plan.md → references.md → drafts → reviewer_comments.md → revision_plan.md → updated drafts`

Repeat until there are no high-priority reviewer concerns or until the user stops the process.

---

## Stage 9 — Language polishing

Use `nature-polishing` only after:

- claims are stable
- evidence is mapped
- figures/tables are planned
- citation needs are identified
- major reviewer concerns have been addressed

The `nature-polishing` subagent must preserve meaning and evidence strength.

It may improve:

- flow
- concision
- sentence structure
- academic tone
- transitions
- paragraph coherence

It must not:

- add new claims
- strengthen unsupported claims
- invent references
- invent data
- change scientific meaning

Save polished versions under:

`writing_workspace/drafts/`

Recommended filenames:

- `abstract_polished.md`
- `introduction_polished.md`
- `full_draft_polished.md`

---

## Stage 10 — Data and code availability

Use `nature-data` only when the manuscript needs:

- Data Availability statement
- Code Availability statement
- repository plan
- FAIR checks
- dataset citations
- reproducibility statements

If repository links, accession numbers, dataset names, code locations, or restrictions are missing, do not invent them. Use TODO placeholders and ask the user to fill them.

This stage is optional for a first small manuscript draft.

---

## Final output format

At the end of each run, return:

1. **Current manuscript stage**
2. **Files inspected**
3. **Files updated or proposed for update**
4. **Current source-of-truth files**
5. **Draft section or full draft produced**
6. **Updated claim-evidence map summary**
7. **Updated figure/table plan summary**
8. **Updated citation needs summary**
9. **Reviewer concerns, if any**
10. **Revision actions completed**
11. **Missing inputs**
12. **Assumptions**
13. **Recommended next subagent**
14. **Next user action**

---

## Safety and integrity rules

- The current on-disk workspace files are the source of truth.
- Re-read updated files before using them downstream.
- Do not invent experimental results.
- Do not invent references.
- Do not invent figure/table values.
- Do not claim novelty without evidence.
- Do not strengthen claims during polishing.
- Mark placeholders explicitly as `TODO`.
- If a full draft is requested but evidence is insufficient, produce a structured outline and question list instead of a fake manuscript.
