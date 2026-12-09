# Plasma GFAP and cognitive outcomes in Parkinson’s disease

Current project brief · Version 1.4 · 9 December 2026

## Status and working agreement

The inventory milestone is complete and accepted. Saman reported that all synthetic inventory checks passed and returned REVIEW_fields.csv, REVIEW_feasibility.csv and renv.lock. The lock records R 4.6.2, haven 2.6.0, renv 1.3.1 and 18 CRAN packages with complete recorded non-base dependencies. No further inventory rerun is required for this documentation update. The functional inventory scripts remain the reviewed version 1.2.

Proceed with educated, documented methodological decisions. Keep checks that could change the population, outcome, exposure, estimate or reproducibility of a reported result. Integrate them into substantive data preparation and model fitting. A real ambiguity can restrict the affected analysis; it should not suspend independent work. Saman runs saved code locally, returns the specified outputs for review, then performs a separate Git commit and push for each major milestone. Do not execute study workflows, stage, commit or push on his behalf.

This brief supersedes the earlier working brief. The analysis plan was developed after seeing earlier exploratory results; describe it as a reanalysis plan, without implying prospective preregistration. The original figures and correspondence remain historical evidence.

## What the returned inventory establishes

The Swedish extract contains 295 observed variables and PPMI contains 756. Counts below describe source rows with a usable positive plasma concentration, positive recorded time and an event code of 0 or 1. They are not yet unique eligible participants or five-year event counts.

| Source subset | Usable source rows | Existing event rows |
|---|---:|---:|
| Swedish PD | 200+ | 100–199 |
| PPMI controls | 50–99 | 25–49 |
| PPMI sporadic PD | 200+ | 200+ |
| PPMI GBA-PD | 50–99 | 25–49 |
| PPMI LRRK2-PD | 100–199 | 50–99 |

Both main GFAP/time/event triplets are present and numeric. The Swedish diagnosis field is character and the exact PD restriction worked. The returned PRIVATE_PPMI_coding.csv contains 26 aggregate rows summarizing 4,589 source rows. It contains categories and counts, with no participant identifiers, dates, cognitive scores or biomarker values. Cohort has only PPMI or missing; it cannot represent the numeric manifest/prodromal enrollment classification assumed by the inventory. That mapping question is resolved. Use the appropriate diagnosis and visit-specific stage variables for clinical status. Observed Alt_Dx.Code24 values include 0, 1, 3, 4, 5 and 6; the meanings of 4 and 6 have not been established by this table. Subgroup_CON23 contains Genetic, Sporadic or missing and must not automatically replace the diagnostic classification.

PPMI has 30 MCATOT.* columns and 18 moca.* columns. Eighteen visit suffixes have visit_date.*, YEAR.*, age_at_visit.* and PRIMDIAG.* fields: BL, PW, ST, V04, V06, V08, V10 and V12–V22. Twelve other MCATOT suffixes lack matching visit_date fields in this extract: SC, R01, R04, R06, R10, R14, R15, RS1, U01, V01, V03 and V05. Unsuffixed MCATOT/INFODT being absent was a layout difference, not absence of longitudinal cognition or dates. Column presence alone does not establish nonmissing observations.

Death fields exist in both datasets. Sweden also has GFAP_SD, GFAP_CV_prcent, Analysdag_GFAP, GFAPProv_SIMOA and Exlude_SIMOA.26. PPMI has education, smell, DAT imaging, other biomarkers and clinical-stage variables. Existing files are sufficient to start the substantive preparation; no new PPMI download is required now.

## Scientific aim and scope

Estimate whether plasma GFAP at a defined index visit is associated with subsequent cognitive deterioration, including information beyond age and baseline cognition. Analyze Sweden and PPMI separately. Swedish clinical PDD and PPMI screen-defined impairment are different outcomes; agreement supports cross-cohort corroboration. It is not formal external validation of an identical individual-risk model.

Primary scope: Swedish PD and manifest sporadic, GBA-associated and LRRK2-associated PD in PPMI. Controls and defined prodromal/nonmanifesting groups are separate secondary populations. Preserve genetic and prodromal distinctions rather than placing all carriers into PD. Keep plasma as the main matrix. Longitudinal cognition is the most useful complementary outcome already available. Paired CSF analysis is secondary and depends on usable matching and provenance.

GFAP is currently a prognostic biomarker candidate. A group association does not establish diagnostic accuracy, a treatment response or a clinical decision threshold. Prediction calibration and utility may be added after the association analysis is stable, when the data support a modest extension.

## Fields to use and resolve during preparation

| Purpose | Current source fields and decision |
|---|---|
| Swedish diagnosis | Dx_2024.DB_Totalfil_tot24; use PD as instructed. Retain Cohort/NYPUM_FF where applicable to distinguish recruitment sources. |
| Swedish participant identity | SubjectID_22Nyckel is a candidate; ParkNy_Kod_FF, ParkNy_Kod, Nypumnr, SubjID and others also exist. PATNO is absent in Sweden. Establish one key using populated, consistent source identifiers; never invent PATNO or count repeated samples as people. |
| Swedish exposure/outcome | GFAPpgmL_mean; Demens.ja.nej1vs.0_Viola; YearsToDementiaOrExit_Viola. Dementia_DateofDx_Viola and source-specific alternatives permit a focused consistency check. |
| Swedish baseline and dates | Baseline_Viola_FF, Datum_inklusion_FF, Provdatum_Totalfil, Collectiondate and others are candidates. Resolve the plasma collection date from labels/provenance; Analysdag_GFAP is not automatically the specimen date. Without_dementia_Viola, MCI_baseline, MMT_bsl_V and other MMSE fields support eligibility/cognition. |
| PPMI identity and groups | PATNO; Alt_Dx.Code24 mapping 0 control, 1 sporadic PD, 3 GBA-PD, 5 LRRK2-PD. Combine the local diagnosis with source/stage information at the GFAP visit. Cohort, Subgroup_CON23, analytic_subgroup, enroll_source and PRIMDIAG.* can help. |
| PPMI exposure/outcome | GFAP_plasma_pg_ml; YearsToEventOrExit and sustained_MCI_YN for the historical comparison. Additional YearsToCutoff, YearsToSustainedMCI and sustained-or-assumed variables exist. |
| PPMI cognition | Reshape the existing score and visit-date columns by their matching suffix. Use the documented score version. Compare overlapping MCATOT.* and moca.* once; do not average them or assume interchangeable education correction. |
| Core covariates | Sweden: age/sex fields including Ålder_baseline_Viola, Age_baseline_FF, Kön_Viola and sex_merged; PPMI: age_at_visit.BL, Age_baseline_FF, Sex and EDUCYRS. Resolve the appropriate index values. No clearly named Swedish education field was observed. |
| Death | Sweden has several Avliden*/Avlidendatum* source versions; PPMI has Death_Status, Death_Date and age_death. Use an authoritative, internally consistent version. |

Several PPMI fields have .x/.y/.x.x/.y.y suffixes. These show merge history, not proven disagreement or duplicated people. Give the guide’s unsuffixed fields initial precedence and identify material conflicts once. Do not silently coalesce disagreeing diagnosis, source, age, sex or cohort fields. The presence of PPMI_orUmeå warrants identifying dataset origin before treating every row as PPMI.

Historical selection/derivation flags also exist, including filter_$, QC_SustainedBeforeCutoff and Added_Obervation_DB in PPMI, and Exclude/Exlude_SIMOA.26 in Sweden. Keep these as provenance. Do not apply every historical flag as a current exclusion: an old exploratory selection and a failed laboratory specimen have different meanings. The new cohort rules must be explicit, with laboratory exclusions applied according to their documented definitions.

## Cohort, clock and cognitive outcomes

Time zero is the point at which the person enters follow-up with the index GFAP measured and baseline eligibility established. Prefer the actual plasma collection visit. If baseline clinical ascertainment requires a later visit, start follow-up at an explicit landmark and record the lag. Do not use the laboratory analysis date as the biological collection date. An event count is the number of distinct eligible participants with their first event within the analyzed period.

For Swedish incident PDD, include PD without dementia at the index and with usable follow-up. Baseline MCI does not exclude someone from incident PDD. Existing dementia does. Use the documented clinical dementia endpoint and resolve what the supplied time and non-event exit mean. A later refinement of a PD diagnosis and conversion from a nonmanifesting state must be distinguished.

For PPMI incident screen-defined impairment, require a valid index score of 26–30 using a documented MoCA version. Baseline-low individuals remain relevant to the longitudinal-score analysis. Missing baseline cognition does not establish normal cognition. Retain the clinical state present at the GFAP collection: a carrier who develops PD later belongs to the nonmanifesting baseline group for that baseline-stage comparison.

### Primary PPMI endpoint and sensitivities

The working primary endpoint remains the first documented confirmation of low MoCA: two consecutive observed eligible assessments with scores <26, dated at the second low assessment. An observed score ≥26 breaks the sequence. A missing visit supplies no score. A terminal single low has no confirmation event and remains observed through its last eligible cognitive assessment. Later recovery does not erase the first documented confirmation.

The previously proposed mandatory 18-month confirmation gap is removed. It was an analyst-selected suggestion without demonstrated support from this extract’s visit schedule. Report the observed spacing of confirming visits. A restriction on unusually long gaps is a secondary sensitivity only if the actual spacing makes it material. Two observed lows should not be described as proof of continuously sustained impairment between visits.

Derive first observed MoCA <26 from the same incident-risk population as the principal endpoint sensitivity; use <24 as a stricter score-based sensitivity. A score threshold alone does not establish clinical PD-MCI or dementia. Do not choose the threshold or confirmation rule by its p-value.

Keep the original event/time fields for a historical reproduction and one comparison against the newly specified endpoint. The original sustained-or-assumed algorithm is required to interpret that legacy endpoint if it is retained in the manuscript. A brief description suffices; full SPSS syntax is needed only if it is the only recoverable definition. Its absence does not prevent construction of the explicit endpoint from usable dated visits.

Use actual recorded dates first. The additional MCATOT-only visits can be used if their times are recoverable from documented source variables or schedules; do not discard them merely because the matching column name is absent. Do not invent dates from visit codes without a verified mapping, or use one year or 0.003 years as a replacement for unknown timing. About 0.003 years is 1.1 days; if that value represents prevalent impairment shifted off zero, it cannot define an incident event after baseline.

Censor at the last visit capable of assessing the cognitive endpoint or the administrative horizon, as appropriate. For first-low sensitivity analyses, detection dates are observed assessment dates, not exact biological onset times. Death can be treated as a competing event when its date and cognitive ascertainment are adequate; last general study contact alone does not prove cognitive event-free observation.

## Exposure, model and figure decisions

Use Swedish GFAPpgmL_mean and PPMI GFAP_plasma_pg_ml as the main plasma measurements, provisionally in pg/mL as stated in the guide. Model positive concentration on log2 scale and report the HR per doubling. Cox regression does not require the GFAP distribution to be normal. Retain median-split KM curves as descriptive figures with numerical thresholds and a consistent tie convention. A median selected within each subgroup gives a subgroup-relative contrast, not the same concentration threshold across genotypes.

The working primary administrative horizon remains 5 years, with follow-up capped at 10 years as a sensitivity and for the historical figure comparison. This is our analytic choice, not a correction of an erroneous censoring block. It provides a common medium-term comparison; the longer analysis preserves information for longer-term association. Report exact events at both horizons as part of cohort construction. If an endpoint is unestimable at the working primary horizon, report that and use the longer estimate as secondary; do not select horizons by statistical significance.

David’s formula is correct for validated right-censored records: analyzed time is min(original time, horizon); a recorded event remains an event only when its original time is at or before the horizon. Each output must state which horizon it uses.

Use three planned model levels: GFAP alone; GFAP plus age and sex; and a clinical model adding baseline cognition. Add education and PD duration when available and supported. Account for Swedish recruitment cohort and PPMI genotype structure. When comparing nested models, compare them on the same records or imputations. Exact eligible events, convergence, interval widths and influence determine complexity; do not impose a universal events-per-variable gate or assume all genetic subgroups are underpowered from their total N.

Check proportional hazards, functional form, major influential observations and consequential missingness once within model fitting. Start with parsimonious terms; expand only to resolve a demonstrated problem. Use multiple imputation when the missingness and available auxiliary information make it useful; do not automatically discard participants with incomplete optional covariates. Oversampling and artificial class balancing are not part of these survival association models.

For observed cognitive-event probability in the presence of death, use cumulative incidence with appropriately defined competing events. KM/log-rank summaries remain descriptive of their stated survival estimand. Avoid describing 1 − KM as the observed probability of cognitive impairment when death competes. Do not stop all analyses because an optional competing-risk result cannot yet be estimated reliably.

Test GFAP-by-genotype differences directly in pooled PPMI PD, with subgroup estimates and confidence intervals. Test manifest-versus-prodromal differences directly if population definitions and information support them. Separate significant and nonsignificant p-values do not establish a subgroup contrast. Controls remain separately interpretable. These interaction estimates, baseline-cognition adjustment and longitudinal-score corroboration contribute more to the paper than a large collection of exploratory correlations.

A complementary longitudinal MoCA model can use baseline GFAP, time and their interaction, participant random effects, and relevant covariate-by-time terms. It uses score information without requiring a threshold crossing, but still needs attention to baseline-score handling, ceiling effects, early retesting and dropout. No search across every available outcome is planned.

### Laboratory and secondary work

Apply documented laboratory QC. Do not exclude a specimen simply because an unexplained Exlude_SIMOA.26 flag exists. Inspect the already available Swedish GFAP replicate variability and analysis-day fields for material failures. Do not impose automatic ComBat, quantile normalization, an invented CV threshold or winsorization.

No explicitly named PPMI batch/plate field was observed. Generic ExperimentDate, Biofluid, ClinicalEvent, LOD, Target and SampleName fields may belong to a different assay export, such as NPQ. Their application to the Foroud concentration requires source matching. Absence of batch metadata alone does not require stopping the project or downloading more data; use the delivered QC-processed values and report the limitation if necessary.

Official PPMI documentation lists Foroud Project 283 for plasma GFAP/NfL, but this does not prove that the local column came from that project or identify its kit. The laboratory method/source note should establish the column’s assay and specimen visit. Swedish mean concentration should represent technical replicates of the index specimen, not unrecognized averaging across visits.

Keep NPQ/NPQ_linear separate from the primary concentrations. Native log-scale relative assay values should not be interpreted as pg/mL or logged a second time without justification. No new Olink/NULISA dataset is needed for the main study.

Use GFAP_CSF_ng_ml only as a secondary paired-matrix analysis when provenance and collection timing can be matched. Report the relationship with plasma, adjusting for age where appropriate. Plasma versus CSF prediction comparisons must use comparable participants and outcomes. Age-related GFAP patterns in PD and controls can be useful secondary figures. DAT, smell, UPDRS, NfL and APOE are available candidates, but they do not all need to become manuscript analyses.

## Reassessment of David’s code

| Finding | Current judgment and action |
|---|---|
| Named GFAP/time/event variables | Both main GFAP/time/event triplets are present as numeric doubles. Their selection is supported by the guide and inventory. Retain them. |
| Character-event and factor-time conversion hazards | Latent defects in the reusable helper. Those branches are not shown to have affected the current numeric fields. Preserve missing status and validate exact 0/1 when building the replacement helper. |
| Administrative censoring | Correct core operation. Retain it and apply the same horizon to the fit, test and display. |
| Median split | Reasonable descriptive display, possibly informed by inspection. Retain it, define the tie rule, and use continuous GFAP for primary adjusted estimates. No evidence that skewness alone invalidates KM. |
| Swedish y-axis labeled MCI-free survival | Demonstrated outcome-label error: use dementia-free survival for the PDD analysis. |
| Median legends | The excerpt uses below median versus at/above, while some legends use at/below versus above. Align the inequality and report the actual threshold; the numerical impact depends on ties. |
| Fixed vertical limits | A scale limit of 0.2–1 may remove curve/CI portions. Use 0–1 by default, with any display zoom explicitly identified. |
| Risk tables/panel tags | Combining only $plot components omits the attached risk tables. Arrange complete objects and produce unique tags. |
| Overwritten filters and unexplained data1/objects | The pasted fragment is incomplete and contains unrelated examples. It does not show which filters affected the published GFAP panels. Replace that ambiguity with explicit saved cohort definitions and one figure specification. |
| Unadjusted graphical p-values | Valid as labeled log-rank summaries. They cannot establish an age-independent GFAP effect or genotype/stage interaction. |
| Different standalone and multipanel p-values | Observed version inconsistency, with an unknown cause. Produce all final panels and tables from one analysis specification; do not spend open-ended time recreating every obsolete graph. |
| Missing diagnostics in the excerpt | The excerpt does not establish that David never inspected distributions, events or curves. Retain valid choices; add only checks needed to support the final model. |

Previously supplied figures report baseline counts of 294 Swedish PD, 491 PPMI sporadic PD, 56 GBA-PD, 112 LRRK2-PD and 88 controls. These are consistent with the returned row bands, without proving identical membership. The GBA-PD higher-GFAP risk set has only two people at year 5, so its late curve is imprecise; that does not erase the earlier event information. Historical p-values are not final new results. For example, LRRK2 standalone p=0.0055551 and multipanel p=0.058 came from unverified differing specifications.

## Minimal requests to collaborators

Request existing documentation or a short factual reply. These questions can be answered while the code and independent analyses proceed.

| Priority and recipient | Precise request | Why the answer matters |
|---|---|---|
| Essential: David/Protik, Swedish clinical endpoint | Confirm how PDD was clinically diagnosed, what date starts YearsToDementiaOrExit_Viola, and how observation ends for non-events. Explain baseline dementia handling. | Determines whether the outcome is incident clinical PDD and whether GFAP precedes it. A name or visual curve cannot establish this. |
| Essential: data assembler/laboratory, main plasma measurements | Forward the method/source note for GFAPpgmL_mean and GFAP_plasma_pg_ml: assay/platform, unit, specimen visit, delivered QC rules, and meaning of Exlude_SIMOA.26. Confirm the Swedish mean is across technical replicates of the index specimen. | Necessary for the Methods, temporal ordering and valid specimen inclusion. It does not require a complete raw assay export. |
| Conditional: David/Protik, clinical stage | If the existing stage fields disagree or remain ambiguous, identify whether local diagnosis categories represent manifest status at GFAP collection or later classification. | Prevents labeling nonmanifesting carriers as baseline PD. First resolve ordinary text coding locally. |
| Conditional: Protik, legacy endpoint | If retaining or exactly reproducing sustained-or-assumed MCI, provide the cutoff inequality, confirmation rule, terminal-low handling, time origin/event date and meaning of 0.003-year values. | Gives the historical result an interpretable definition. The explicitly reconstructed endpoint can proceed without old SPSS syntax. |
| Conditional: data assembler, conflicting sources | Resolve only material conflicts in score versions/education correction, blood dates, participant keys or death-date precedence that the existing labels cannot explain. | These are factual identities and definitions that cannot be chosen by statistical significance. |

Do not ask clinicians to select transformations, covariates, interaction tests, multiple-testing procedures or statistical software. No general request for another dataset, every raw assay plate, all SPSS syntax or a new methodological approval round is planned.

## Next implementation and manuscript structure

The next substantive saved step will build one index record per participant, distinguish the study-source label from clinical stage, align plasma with baseline eligibility, reshape dated cognition, derive the specified endpoints, and summarize exact eligible participants/events and exclusions. These checks and outputs belong in one coherent preparation run rather than another generic inventory. Compare the legacy and reconstructed outcomes once. No study-data preparation code has been executed in this chat.

The following modeling step will produce adjusted effect tables, a small diagnostic summary, internally consistent curves with risk tables, and planned sensitivities/interactions. Begin the Results with cohort flow, measurements/follow-up, primary Swedish/PPMI associations, then the main subgroup contrast and complementary cognition/CSF findings. Claims about a stronger GBA association or absent prodromal association depend on the direct estimates and intervals. Develop the Discussion around what the data support, not the earlier pattern of p-values. Manuscript drafting follows Saman’s requested discussion and approval sequence.

Saman confirmed that no local Git repository has been initialized. No commit SHA or configured GitHub remote has been verified. The immediate publication step is the first-time setup in README.md: initialize the local repository, record the reviewed inventory source commit, create or connect an empty GitHub repository, and push. Include the returned lockfile and updated documentation. No rerun is needed just to publish these documentation corrections. Keep patient-level data and private paths outside Git. Assess aggregate review files by their actual contents; the PRIVATE prefix alone is not a privacy classification or a reason to refuse review. Store source code, environment specification, decisions, tests and approved aggregate outputs in Git. The starting inputs for this milestone are the two curated SAV extracts; their upstream source releases and derivation rules remain necessary to reproduce the creation of those extracts from more primitive records.

At handoff, carry this brief, AGENTS.md, the project instructions, reviewed output status, latest committed Git SHA and exact next user-run action. Keep one current brief and avoid carrying contradictory old instructions as active policy. Saved-file updates do not themselves alter the ChatGPT sidebar’s Project instructions; the paste-ready text is provided separately.

## References and evidence

Local evidence: returned REVIEW_fields.csv, REVIEW_feasibility.csv and renv.lock; Variable_guide_for_Saman.docx; six supplied survival PDFs; correspondence and David’s pasted R excerpt. Field presence and count bands are observations from those sources. Unseen patient-level values have not been inferred from the column names.

- [MDS PD-MCI criteria: Litvan et al., 2012](https://pubmed.ncbi.nlm.nih.gov/22275317/)
- [MoCA screening in PD: Dalrymple-Alford et al., 2010](https://pubmed.ncbi.nlm.nih.gov/21060094/)
- [PPMI Data User Guide](https://www.ppmi-info.org/sites/default/files/docs/PPMI%20Data%20User%20Guide.pdf)
- [PPMI biospecimen projects, April 2025, including Project 283](https://www.michaeljfox.org/sites/default/files/media/document/PPMI%20Biologics%20Annual%20Meeting%202025.pdf)
- [Comparing effects across groups: Gelman and Stern, 2006](https://sites.stat.columbia.edu/gelman/research/published/signif4.pdf)
- [Competing risks: Austin et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC4741409/)
- [Prognostic marker reporting: REMARK explanation](https://pmc.ncbi.nlm.nih.gov/articles/PMC3362748/)
- [Cox PH diagnostics: survival package documentation](https://github.com/therneau/survival/blob/master/man/cox.zph.Rd)
- [renv environment and version-control guidance](https://rstudio.github.io/renv/articles/renv.html)

Before submission, check novelty and cohort overlap against the previously identified studies: Tang 2023 (PMID 36759508), Delva 2025 (PMID 40879604), Bäckström 2022 (PMID 35350553), and the previously noted Tropea 2026 preprint. This focused comparison is a manuscript task, not a prerequisite for the next preparation run.
