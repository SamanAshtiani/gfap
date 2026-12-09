# GFAP study, step 1. Version 1.2, 2026-12-09.
# All files are read locally. Required arguments: Swedish SAV, PPMI SAV,
# and a new private output directory. Both input datasets are SPSS files.
# REVIEW files contain column names/types or broad count bands. Inspect locally
# before release. PRIVATE files are for local use only.

# A case-insensitive unique match accommodates COHORT versus Cohort.
# An ambiguous match must be resolved from the source dictionary.
match_field <- function(data, wanted) {
  matches <- which(tolower(names(data)) == tolower(wanted))
  if (length(matches) == 1L) return(matches)
  NA_integer_
}

column <- function(data, wanted) {
  idx <- match_field(data, wanted)
  if (is.na(idx)) return(rep(NA, nrow(data)))
  data[[idx]]
}

# Remove SPSS value labels without changing the recorded code. Numbers are
# parsed from the source values, never from a factor's internal indices.
codes <- function(x) {
  x <- haven::zap_labels(x)
  value <- trimws(as.character(x))
  if (is.numeric(x) && !inherits(x, c("Date", "POSIXt", "difftime"))) {
    integer_code <- is.finite(x) & x == trunc(x)
    value[integer_code] <- sprintf("%.0f", x[integer_code])
    value[!is.finite(x)] <- NA_character_
  }
  value[value == ""] <- NA_character_
  value
}

numbers <- function(x) {
  if (inherits(x, c("Date", "POSIXt", "difftime"))) {
    return(rep(NA_real_, length(x)))
  }
  x <- haven::zap_labels(x)
  if (!is.numeric(x)) x <- suppressWarnings(as.numeric(as.character(x)))
  as.numeric(x)
}

# Accept only an explicit PD string or the SPSS code carrying that exact label.
# For other encodings the audit reports unresolved and retains the dictionary.
swedish_pd <- function(x) {
  labels <- attr(x, "labels", exact = TRUE)
  pd_codes <- unname(labels[toupper(trimws(names(labels))) == "PD"])
  raw <- toupper(codes(x))
  if (length(pd_codes) > 1L) return(NULL)
  if (length(pd_codes) == 0L && !any(raw == "PD", na.rm = TRUE)) return(NULL)
  raw %in% c("PD", codes(pd_codes))
}

# Use exact raw code matches only. Return NULL when the field was absent
# or ambiguous, so an unavailable column never implies an empty subgroup.
matching_code <- function(data, field, value, recognized) {
  if (is.na(match_field(data, field))) return(NULL)
  x <- column(data, field)
  raw <- codes(x)
  labels <- attr(x, "labels", exact = TRUE)
  if (length(labels)) {
    missing_label <- grepl("unknown|missing|not known|unspecified|unclassified|not assigned|okänd|saknas",
                           names(labels), ignore.case = TRUE)
    raw[raw %in% codes(unname(labels[missing_label]))] <- NA_character_
  }
  if (!any(raw %in% recognized)) return(NULL)
  raw %in% value
}

intersection <- function(left, right) {
  if (is.null(left) || is.null(right)) return(NULL)
  left & right
}

count_band <- function(n) {
  as.character(cut(n, c(-Inf, 9, 24, 49, 99, 199, Inf),
                   labels = c("0-9", "10-24", "25-49", "50-99", "100-199", "200+")))
}

field_report <- function(data, dataset, wanted, basis = "guide_or_analysis_excerpt") {
  status <- vapply(wanted, function(nm) {
    n <- sum(tolower(names(data)) == tolower(nm))
    if (n == 1L) "present" else if (n == 0L) "absent" else "ambiguous"
  }, character(1))
  type <- vapply(wanted, function(nm) {
    i <- match_field(data, nm)
    if (is.na(i)) return(NA_character_)
    typeof(data[[i]])
  }, character(1))
  data.frame(dataset = dataset, field = wanted, basis, status, storage_type = type,
             row.names = NULL)
}

# SPSS uses 'label' for one variable description and 'labels' for the
# category-to-code mapping. Exact matching prevents confusing these two.
variable_description <- function(x) {
  lab <- attr(x, "label", exact = TRUE)
  paste(as.character(lab), collapse = " | ")
}

# Regression check for the reported length-21 metadata failure. These values
# are invented. The check runs before either study file is read.
check_variable_description <- function() {
  categories_only <- structure(
    1:21, labels = setNames(1:21, paste("Category", 1:21))
  )
  described <- categories_only
  attr(described, "label") <- "Synthetic description"
  multiple_description <- structure(1, label = c("First", "Second"))
  actual <- vapply(
    list(categories_only, described, multiple_description, 1:3),
    variable_description, character(1)
  )
  stopifnot(identical(actual, c("", "Synthetic description", "First | Second", "")))
}

dictionary <- function(data, dataset) {
  data.frame(dataset = dataset, variable = names(data),
             class = vapply(data, function(x) paste(class(x), collapse = "/"), character(1)),
             description = vapply(data, variable_description, character(1)),
             n_missing = vapply(data, function(x) sum(is.na(x)), numeric(1)),
             row.names = NULL)
}

# This table uses only the supplied diagnosis/enrolment/source fields.
# Keep labels and exact frequencies private. No identifier values are written.
category_text <- function(data, field) {
  if (is.na(match_field(data, field))) return(rep("<field unavailable>", nrow(data)))
  x <- column(data, field)
  value <- codes(x)
  labels <- attr(x, "labels", exact = TRUE)
  if (length(labels)) {
    idx <- match(value, codes(unname(labels)))
    known <- !is.na(idx)
    value[known] <- paste0(value[known], " [", names(labels)[idx[known]], "]")
  }
  value[is.na(value)] <- "<missing>"
  value
}

keys <- function(data) {
  id <- codes(column(data, "PATNO"))
  id[!is.na(id)]
}

key_report <- function(data, dataset) {
  available <- !is.na(match_field(data, "PATNO"))
  id <- keys(data)
  data.frame(dataset = dataset, rows = nrow(data), columns = ncol(data),
             PATNO_available = available,
             rows_missing_PATNO = if (available) nrow(data) - length(id) else NA_integer_,
             distinct_PATNO = if (available) length(unique(id)) else NA_integer_,
             PATNO_with_multiple_rows = if (available) sum(table(id) > 1L) else NA_integer_)
}

# Review counts are rows, pending participant-key, baseline and endpoint checks.
# A usable row here has strictly positive finite time and plasma concentration,
# and event code 0 or 1. This is an inventory rule, not a final eligibility rule.
row_counts <- function(data, dataset, groups, gfap, time, event) {
  g <- numbers(column(data, gfap))
  t <- numbers(column(data, time))
  e <- numbers(column(data, event))
  id <- codes(column(data, "PATNO"))
  fields_ok <- all(!is.na(vapply(c(gfap, time, event),
                                  function(nm) match_field(data, nm), integer(1))))
  valid <- is.finite(g) & g > 0 & is.finite(t) & t > 0 & e %in% c(0, 1)
  rows <- lapply(names(groups), function(group) {
    selected <- groups[[group]]
    resolved <- !is.null(selected) && fields_ok
    keep <- valid & (if (resolved) selected else FALSE)
    status <- if (resolved) "available" else "unresolved_fields_or_group"
    if (resolved && any(selected) && !any(e[selected] %in% c(0, 1))) {
      status <- "event_codes_unresolved"
    }
    if (resolved && any(selected) && !any(is.finite(g[selected]) & g[selected] > 0)) {
      status <- "plasma_values_unusable"
    }
    if (resolved && any(selected) && !any(is.finite(t[selected]) & t[selected] > 0)) {
      status <- "followup_values_unusable"
    }
    n <- function(flag) if (resolved) sum(flag, na.rm = TRUE) else NA_integer_
    data.frame(dataset = dataset, group, status,
               selected_rows = if (!is.null(selected)) sum(selected, na.rm = TRUE) else NA_integer_,
               usable_rows = n(keep),
               distinct_usable_PATNO = if (resolved && !is.na(match_field(data, "PATNO"))) {
                 length(unique(id[keep & !is.na(id)]))
               } else NA_integer_,
               event_rows = n(keep & e == 1), censored_rows = n(keep & e == 0),
               events_by_5y = n(keep & e == 1 & t <= 5),
               events_by_10y = n(keep & e == 1 & t <= 10),
               observed_at_least_5y = n(keep & t >= 5),
               observed_at_least_10y = n(keep & t >= 10),
               events_in_first_0.01_years = n(selected & is.finite(t) & t >= 0 & t <= 0.01 & e == 1),
               event_invalid_or_missing = n(selected & !(e %in% c(0, 1))),
               time_invalid_or_nonpositive = n(selected & !(is.finite(t) & t > 0)),
               gfap_invalid_or_nonpositive = n(selected & !(is.finite(g) & g > 0)))
  })
  do.call(rbind, rows)
}

distribution <- function(data, dataset, field) {
  x <- column(data, field)
  v <- numbers(x)
  finite <- v[is.finite(v)]
  q <- rep(NA_real_, 5)
  if (length(finite)) q <- quantile(finite, c(0, 0.25, 0.5, 0.75, 1), names = FALSE)
  data.frame(dataset = dataset, field, available = !is.na(match_field(data, field)),
             finite_rows = length(finite), missing_or_unusable = sum(!is.finite(v)),
             zero = sum(finite == 0), negative = sum(finite < 0),
             minimum = q[1], q1 = q[2], median = q[3], q3 = q[4], maximum = q[5])
}

main <- function(args, project_dir = NULL) {
  check_variable_description()
  if (identical(args, "--self-test")) {
    message("Inventory metadata regression check passed.")
    return(invisible(NULL))
  }
  if (length(args) != 3L) {
    stop("Usage: Rscript --vanilla R/01_inventory.R SWEDISH_SAV PPMI_SAV NEW_PRIVATE_DIR")
  }
  if (!requireNamespace("haven", quietly = TRUE)) {
    stop("The package 'haven' is unavailable. Open setup.R in RStudio and click Source.")
  }
  if (!all(file.exists(args[c(1, 2)]))) stop("A required source SAV file was not found.")
  sw_file <- normalizePath(args[1], mustWork = TRUE)
  pp_file <- normalizePath(args[2], mustWork = TRUE)
  if (sw_file == pp_file) stop("Provide two distinct SAV files.")
  # Require an existing parent on the user's private storage. Build in a new
  # temporary sibling and rename on success, so a failed run leaves no partial report.
  target <- path.expand(args[3])
  parent <- normalizePath(dirname(target), winslash = "/", mustWork = TRUE)
  target <- file.path(parent, basename(target))
  if (is.null(project_dir)) {
    # This fallback supports the original three-argument command-line entry.
    # The RStudio runner supplies project_dir explicitly, so sourcing a file
    # never depends on Rscript's --file argument.
    script_arg <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
    if (length(script_arg) != 1L) stop("Supply project_dir when calling main() directly.")
    # Rscript encodes spaces in --file as ~+~ in commandArgs(). The normal
    # runner supplies project_dir directly and does not need this fallback.
    script_arg <- gsub("~+~", " ", script_arg, fixed = TRUE)
    project_dir <- dirname(dirname(normalizePath(script_arg, mustWork = TRUE)))
  }
  repo <- normalizePath(project_dir, winslash = "/", mustWork = TRUE)
  if (target == repo || startsWith(target, paste0(repo, "/"))) {
    stop("Choose an output directory outside the code repository.")
  }
  if (file.exists(target)) stop("Output exists. Choose a fresh output directory.")
  work <- tempfile("gfap-inventory-", tmpdir = parent)
  if (!dir.create(work, mode = "0700")) stop("Cannot create private output directory.")
  on.exit(if (dir.exists(work)) unlink(work, recursive = TRUE), add = TRUE)
  save_csv <- function(x, name) {
    write.csv(x, file.path(work, name), row.names = FALSE, na = "", fileEncoding = "UTF-8")
  }

  # haven maps SPSS user-defined missing values to NA. Keep the original
  # value-label dictionaries for diagnostic codes and never print source rows.
  sw <- haven::read_sav(sw_file, user_na = FALSE, .name_repair = "check_unique")
  pp <- haven::read_sav(pp_file, user_na = FALSE, .name_repair = "check_unique")
  sw_g <- "GFAPpgmL_mean"
  sw_t <- "YearsToDementiaOrExit_Viola"
  sw_e <- "Demens.ja.nej1vs.0_Viola"
  sw_dx <- "Dx_2024.DB_Totalfil_tot24"
  pp_g <- "GFAP_plasma_pg_ml"
  pp_t <- "YearsToEventOrExit"
  pp_e <- "sustained_MCI_YN"
  pp_dx <- "Alt_Dx.Code24"
  sw_fields <- c("PATNO", sw_dx, sw_g, sw_t, sw_e, "Demens.ja.nej1vs.0_Viola_Viola23")
  pp_fields <- c("PATNO", pp_dx, "Cohort", "PPMI_orUmeå", "subgroup", "Subgroup_CON23",
                 pp_g, "GFAP_CSF_ng_ml", pp_t, pp_e, "Sex", "Age_baseline_FF",
                 "NPQ", "age_at_visit.BL")
  fields <- rbind(field_report(sw, "Sweden", sw_fields), field_report(pp, "PPMI", pp_fields))
  # Names in clinical source exports may differ in a merged or wide SAV.
  candidates <- c("MCATOT", "COGSTATE", "INFODT", "EVENT_ID", "EDUCYears", "EDUCYRS")
  fields <- rbind(fields, field_report(pp, "PPMI", candidates, "clinical_export_candidate"))
  # Include observed column names to identify cognitive visits, death, assay
  # and covariate fields whose names differ in these curated extracts.
  # This REVIEW file contains schema information only, with no row values.
  fields <- rbind(
    fields,
    field_report(sw, "Sweden", names(sw), "observed_column_name"),
    field_report(pp, "PPMI", names(pp), "observed_column_name")
  )
  key_counts <- rbind(key_report(sw, "Sweden"), key_report(pp, "PPMI"))
  private_dictionary <- rbind(dictionary(sw, "Sweden"), dictionary(pp, "PPMI"))

  # Fingerprint the two supplied SPSS inputs for reproducibility.
  source_files <- c(Sweden = sw_file, PPMI = pp_file)
  save_csv(fields, "REVIEW_fields.csv")
  save_csv(key_counts, "PRIVATE_keys.csv")
  save_csv(private_dictionary, "PRIVATE_dictionary.csv")

  sw_groups <- list(Swedish_PD_exact_label = swedish_pd(column(sw, sw_dx)))
  # Subgroups here are source-file slices. Neither diagnosis at the GFAP draw
  # nor exclusive PPMI membership is verified at this stage.
  dx_codes <- c(controls = "0", sporadic_PD = "1", GBA_PD = "3", LRRK2_PD = "5")
  pp_groups <- lapply(dx_codes, function(code) matching_code(pp, pp_dx, code, dx_codes))
  # Published enrollment codes include legacy 7/8 (genetic registry) and
  # 9 (early imaging). The release-specific local cross-tab must be reviewed.
  # https://rcop.michaeljfox.org/t/which-are-the-correct-identifiers-for-patients-in-the-ppmi-cohort/126
  known_cohorts <- c("1", "2", "3", "4", "7", "8", "9")
  cohort_mask <- function(accepted) matching_code(pp, "Cohort", accepted, known_cohorts)
  manifest_codes <- cohort_mask("1")
  for (label in names(dx_codes)[-1L]) {
    pp_groups[paste0(label, "_and_COHORT1")] <- list(intersection(pp_groups[[label]], manifest_codes))
  }
  pooled <- matching_code(pp, pp_dx, c("1", "3", "5"), dx_codes)
  pp_groups["Dx135_and_COHORT1"] <- list(intersection(pooled, manifest_codes))
  pp_groups["Dx135_and_known_COHORT_except4"] <- list(intersection(pooled, cohort_mask(setdiff(known_cohorts, "4"))))
  pp_groups["COHORT4_any_Dx"] <- list(cohort_mask("4"))
  counts <- rbind(row_counts(sw, "Sweden", sw_groups, sw_g, sw_t, sw_e),
                  row_counts(pp, "PPMI", pp_groups, pp_g, pp_t, pp_e))
  save_csv(counts, "PRIVATE_feasibility.csv")
  review <- counts[c("dataset", "group", "status")]
  review$usable_rows_band <- count_band(counts$usable_rows)
  review$event_rows_band <- count_band(counts$event_rows)
  review[review$status != "available", c("usable_rows_band", "event_rows_band")] <- NA_character_
  save_csv(review, "REVIEW_feasibility.csv")

  # Audit diagnostic codes alongside enrolment cohort/source and subgroups.
  make_cross <- function(data, variables) {
    values <- lapply(variables, function(nm) category_text(data, nm))
    groups <- as.data.frame(setNames(values, variables), check.names = FALSE)
    if (!nrow(groups)) return(cbind(groups, rows = integer(0)))
    aggregate(list(rows = rep(1L, nrow(groups))), by = groups, FUN = sum)
  }
  save_csv(make_cross(sw, c(sw_dx, sw_e)), "PRIVATE_Swedish_coding.csv")
  save_csv(make_cross(pp, c(pp_dx, "Cohort", "PPMI_orUmeå", "subgroup", "Subgroup_CON23", pp_e)),
           "PRIVATE_PPMI_coding.csv")
  summaries <- rbind(distribution(sw, "Sweden", sw_g), distribution(sw, "Sweden", sw_t))
  for (field in c(pp_g, "GFAP_CSF_ng_ml", pp_t, "Age_baseline_FF", "NPQ")) {
    summaries <- rbind(summaries, distribution(pp, "PPMI", field))
  }
  save_csv(summaries, "PRIVATE_distributions.csv")
  save_csv(data.frame(source = names(source_files), md5 = unname(tools::md5sum(source_files))),
           "PRIVATE_source_hashes.csv")
  # Fingerprint source bytes as well as inputs. This remains informative when
  # the run occurs before the reviewed milestone is committed to Git.
  code_names <- c("R/01_inventory.R", "run_step01.R", "setup.R",
                  "tests/test_inventory.R", "renv.lock", "renv/activate.R",
                  "renv/settings.json")
  code_files <- file.path(repo, code_names)
  present <- file.exists(code_files)
  save_csv(data.frame(file = code_names[present],
                      md5 = unname(tools::md5sum(code_files[present]))),
           "PRIVATE_code_hashes.csv")
  writeLines(
    c("Inventory version 1.2", "Metadata regression check passed", capture.output(sessionInfo())),
    file.path(work, "PRIVATE_session.txt")
  )

  if (file.exists(target) || !file.rename(work, target)) stop("Unable to finalize the output directory.")
  message("Inventory complete. Inspect REVIEW_fields.csv and REVIEW_feasibility.csv locally before sharing.")
  invisible(target)
}

# Source this file to load its functions, or use its three-argument CLI.
if (sys.nframe() == 0L) main(commandArgs(trailingOnly = TRUE))
