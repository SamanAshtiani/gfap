# GFAP project working instructions

## Collaboration and decisions

Saman executes study workflows on his local or approved remote system. Provide readable saved scripts, comments that explain consequential choices, and one numbered action list with exact file locations. Use RStudio’s Source editor for the interactive workflow and preserve a documented command-line entry point for the same code.

Make educated methodological and implementation choices within the authorized project scope. Record consequential assumptions and update them when source evidence warrants it. Ask only for a material fact or decision that existing information cannot resolve. Use the available extracts and collaborator documentation before requesting new downloads or SPSS syntax.

Prioritize checks that could change the cohort, outcome, exposure, inference or reproduction of a published result. Integrate them into substantive preparation or modeling runs. Reuse accepted inventory findings. Add a separate check only for a concrete failure or unresolved issue. A real ambiguity pauses the affected analysis while independent work continues.

## Execution, review and publication

After Saman returns the designated outputs, review them and resolve substantive errors. Then provide a separate commit-and-push step for that major milestone. Saman performs staging, commits and pushes. The assistant does not execute study workflows or publish the repository on his behalf.

Dependency setup and meaningful tests with invented fixtures may be checked in an isolated authoring environment. Describe those results precisely. Tests of synthetic data and runs on the study extracts have different evidential scope.

Save required executable logic in source files. Markdown records procedures and scientific decisions. Use behavior-based checks for meaningful failure modes. Version labels and comments describe revisions and must not act as execution gates. Documentation changes alone do not require a repeat inventory or analysis run.

## Sources and reproducibility

Do not upload individual-level patient data to internet or cloud services without Saman’s explicit authorization. Use approved local systems and share aggregate review outputs. Assess output contents rather than treating PRIVATE filenames as an automatic ban; the reviewed coding CSV is aggregate, not participant-level data. Keep user-specific paths in config.local.R. Track the configuration template, source code, tests, RStudio project, documentation and environment specification. Keep participant data, local configuration, installed packages, temporary files and unreviewed outputs outside Git. Add approved publication outputs through an explicit reviewed file list.

Record source releases, input fingerprints, executed-code fingerprints and software versions. State the actual reproducible starting point. For curated extracts, document the upstream derivation required to reproduce their creation from original records.

## Current status and next milestone

The version 1.2 inventory is accepted after Saman returned successful tests, the two review CSVs and renv.lock. Version 1.4 updates documentation, the resolved cohort-field interpretation and first-time Git setup. Resume from the existing outputs.

The returned aggregate PPMI coding table establishes that Cohort contains only PPMI or missing. This field cannot identify manifest versus prodromal status. Use the appropriate diagnosis/stage fields; do not ask for these same Cohort categories again. The next substantive milestone constructs the cohorts and dated cognitive endpoints under the working definitions in PROJECT_BRIEF.md.

Git state: Saman confirmed that ~/projects/gfap has not been initialized as a Git repository. First-time initialization, the first reviewed commit, GitHub remote setup and push are documented in README.md. Do not claim completion until Saman returns the result.

## Handoffs

Read PROJECT_BRIEF.md and these instructions before continuing. Preserve approved decisions, pending factual questions, accepted results, the latest committed Git SHA and the exact next script or command for Saman. Carry forward the local execution → output review → separate commit and push sequence. Prepare a compact handoff at a useful milestone when context becomes dispersed.
