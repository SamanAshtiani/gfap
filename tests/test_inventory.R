# Synthetic regression checks for the GFAP inventory.
# Open the project in RStudio and Source this file, or run from the project root:
# Rscript --vanilla tests/test_inventory.R
# Every SAV file below contains invented values. Temporary files are removed.

run_inventory_tests <- function(project_dir = getwd()) {
  project_dir <- normalizePath(project_dir, winslash = "/", mustWork = TRUE)
  activation_file <- file.path(project_dir, "renv", "activate.R")
  if (file.exists(activation_file)) source(activation_file)
  if (!requireNamespace("haven", quietly = TRUE)) {
    stop("Open setup.R and click Source before running these tests.")
  }
  core_file <- file.path(project_dir, "R", "01_inventory.R")
  runner_file <- file.path(project_dir, "run_step01.R")
  if (!all(file.exists(c(core_file, runner_file)))) {
    stop("Run these tests from the project root containing R/01_inventory.R and run_step01.R.")
  }

  check <- function(condition, description) {
    if (!isTRUE(condition)) stop("FAIL: ", description, call. = FALSE)
    message("PASS: ", description)
  }
  expect_error <- function(expression, pattern, description) {
    error <- tryCatch({ force(expression); NULL }, error = identity)
    check(inherits(error, "error") && grepl(pattern, conditionMessage(error), ignore.case = TRUE),
          description)
  }
  read_report <- function(directory, filename) {
    read.csv(file.path(directory, filename), stringsAsFactors = FALSE,
             check.names = FALSE, na.strings = "")
  }

  # Source the actual implementation. Its CLI guard must allow function loading.
  inventory <- new.env(parent = globalenv())
  sys.source(core_file, envir = inventory)
  check(is.function(inventory$main), "Sourcing the implementation loads its entry point")

  categories <- haven::labelled(
    1:21, labels = setNames(1:21, paste("Category", 1:21))
  )
  described <- categories
  attr(described, "label") <- "Synthetic variable description"
  multiple <- structure(1, label = c("First", "Second"))
  description <- vapply(
    list(categories, described, multiple, 1:3),
    inventory$variable_description, character(1)
  )
  check(identical(description, c("", "Synthetic variable description", "First | Second", "")),
        "Variable descriptions use exact scalar metadata with 21 value labels")
  label_dictionary <- inventory$dictionary(list(category = categories, described = described), "Synthetic")
  check(identical(label_dictionary$description, c("", "Synthetic variable description")),
        "The dictionary handles category labels without a variable description")

  factor_codes <- factor(c("10", "20", NA), levels = c("20", "10"))
  check(identical(inventory$numbers(factor_codes), c(10, 20, NA_real_)),
        "Numeric factor parsing preserves source codes")
  check(identical(inventory$codes(factor_codes), c("10", "20", NA_character_)),
        "Text code extraction preserves factor levels")
  check(identical(inventory$codes(c(10000000, NA_real_)), c("10000000", NA_character_)),
        "Integer identifiers retain non-scientific notation")

  small <- data.frame(gfap = c(100, 200), time = c(1, 2), event = c(0, 0))
  counts <- inventory$row_counts(small, "Synthetic", list(all = c(TRUE, TRUE)),
                                 "gfap", "time", "event")
  check(counts$status == "available" && counts$usable_rows == 2 && counts$event_rows == 0,
        "A known event-free sample reports a genuine zero event count")
  missing_counts <- inventory$row_counts(small, "Synthetic", list(all = c(TRUE, TRUE)),
                                         "absent_gfap", "time", "event")
  unknown_group <- inventory$row_counts(small, "Synthetic", list(all = NULL),
                                        "gfap", "time", "event")
  check(all(is.na(c(missing_counts$usable_rows, missing_counts$event_rows,
                   unknown_group$usable_rows, unknown_group$event_rows))),
        "Absent fields and unresolved groups remain unknown")
  small$event <- c("unresolved", NA_character_)
  bad_codes <- inventory$row_counts(small, "Synthetic", list(all = c(TRUE, TRUE)),
                                    "gfap", "time", "event")
  check(bad_codes$status == "event_codes_unresolved", "Unusable event codes receive an explicit status")

  # Space-containing paths exercise both saved-script entry points and quoting.
  temporary_root <- tempfile("gfap synthetic tests ")
  dir.create(temporary_root)
  on.exit(unlink(temporary_root, recursive = TRUE), add = TRUE)
  test_project <- file.path(temporary_root, "project with spaces")
  dir.create(file.path(test_project, "R"), recursive = TRUE)
  check(all(file.copy(c(core_file, runner_file),
                      c(file.path(test_project, "R", "01_inventory.R"),
                        file.path(test_project, "run_step01.R")))),
        "A temporary project contains the actual saved implementation and runner")
  input_parent <- file.path(temporary_root, "synthetic input")
  output_parent <- file.path(temporary_root, "private results")
  dir.create(input_parent)
  dir.create(output_parent)
  swedish_file <- file.path(input_parent, "Swedish synthetic data.sav")
  ppmi_file <- file.path(input_parent, "PPMI synthetic data.sav")

  swedish <- data.frame(
    PATNO = 1001:1006,
    Dx_2024.DB_Totalfil_tot24 = haven::labelled(c(1, 1, 1, 1, 2, 1), c(PD = 1, Control = 2)),
    GFAPpgmL_mean = c(100, 200, 0, NA, 250, 300),
    YearsToDementiaOrExit_Viola = c(2, 7, 3, 4, 5, 0.003),
    Demens.ja.nej1vs.0_Viola = c(1, 0, 1, 1, 0, 1),
    check.names = FALSE
  )
  ppmi <- data.frame(
    PATNO = 2001:2012,
    Alt_Dx.Code24 = c(0, 0, 1, 1, 3, 3, 5, 5, 1, 3, 5, 1),
    Cohort = haven::labelled(
      c(2, 2, 1, 1, 1, 4, 1, 4, NA, 9, 99, 1),
      c(PD = 1, Control = 2, Prodromal = 4, Early_imaging = 9, Unknown = 99)
    ),
    GFAP_plasma_pg_ml = c(60, 70, 100, 200, 300, 400, 500, 600, 700, 800, 900, 0),
    GFAP_CSF_ng_ml = (1:12) / 10,
    YearsToEventOrExit = c(2, 8, 1, 9, 3, 4, 2, 6, 1, 7, 2, 4),
    sustained_MCI_YN = c(1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 0, 1),
    Sex = rep(c(0, 1), 6),
    Age_baseline_FF = 50:61,
    Synthetic_category = haven::labelled(1:12, labels = setNames(1:21, paste("Category", 1:21))),
    check.names = FALSE
  )
  ppmi[["PPMI_orUmeå"]] <- rep(1, nrow(ppmi))
  haven::write_sav(swedish, swedish_file)
  haven::write_sav(ppmi, ppmi_file)
  input_hashes <- tools::md5sum(c(swedish_file, ppmi_file))

  core_output <- file.path(output_parent, "core run")
  completed <- inventory$main(c(swedish_file, ppmi_file, core_output), project_dir = test_project)
  check(identical(completed, normalizePath(core_output, winslash = "/", mustWork = TRUE)),
        "The core returns its completed output directory")
  expected_files <- c(
    "REVIEW_fields.csv", "REVIEW_feasibility.csv", "PRIVATE_keys.csv",
    "PRIVATE_dictionary.csv", "PRIVATE_feasibility.csv", "PRIVATE_Swedish_coding.csv",
    "PRIVATE_PPMI_coding.csv", "PRIVATE_distributions.csv", "PRIVATE_source_hashes.csv",
    "PRIVATE_code_hashes.csv", "PRIVATE_session.txt"
  )
  check(all(file.exists(file.path(core_output, expected_files))),
        "The synthetic SAV pair produces every inventory deliverable")
  feasibility <- read_report(core_output, "PRIVATE_feasibility.csv")
  sw <- feasibility[feasibility$group == "Swedish_PD_exact_label", ]
  pooled <- feasibility[feasibility$group == "Dx135_and_COHORT1", ]
  excluding_prodromal <- feasibility[feasibility$group == "Dx135_and_known_COHORT_except4", ]
  check(nrow(sw) == 1L && sw$selected_rows == 5 && sw$usable_rows == 3 && sw$event_rows == 2,
        "The Swedish PD subset and positive-value rules give the expected counts")
  check(nrow(pooled) == 1L && pooled$usable_rows == 4 && pooled$event_rows == 2,
        "Pooled diagnosis and COHORT 1 rules give the expected counts")
  check(nrow(excluding_prodromal) == 1L && excluding_prodromal$usable_rows == 5 &&
          excluding_prodromal$event_rows == 3,
        "The non-prodromal subset excludes missing and unknown cohort codes")
  fields <- read_report(core_output, "REVIEW_fields.csv")
  check(any(fields$field == "Synthetic_category" & fields$basis == "observed_column_name"),
        "The field report includes observed schema names")

  expect_error(inventory$main(c(swedish_file, ppmi_file, core_output), project_dir = test_project),
               "exists|fresh", "An existing output directory is protected from overwrite")
  blocked_output <- file.path(test_project, "blocked output")
  expect_error(inventory$main(c(swedish_file, ppmi_file, blocked_output), project_dir = test_project),
               "outside|repository", "Outputs inside the code repository are rejected")
  check(!file.exists(blocked_output), "The rejected repository output was never created")

  # Missing event metadata must yield blank review counts, not zero bands.
  unresolved_file <- file.path(input_parent, "PPMI missing event.sav")
  ppmi$sustained_MCI_YN <- NULL
  haven::write_sav(ppmi, unresolved_file)
  unresolved_output <- file.path(output_parent, "unresolved run")
  inventory$main(c(swedish_file, unresolved_file, unresolved_output), project_dir = test_project)
  unresolved <- read_report(unresolved_output, "REVIEW_feasibility.csv")
  unresolved <- unresolved[unresolved$dataset == "PPMI", ]
  check(all(unresolved$status != "available") && all(is.na(unresolved$usable_rows_band)) &&
          all(is.na(unresolved$event_rows_band)),
        "Unavailable event fields yield unknown review counts after SAV import")

  # Write the same local configuration the user supplies to the saved runner.
  config <- list(swedish_file = swedish_file, ppmi_file = ppmi_file, output_parent = output_parent)
  config_lines <- paste0(names(config), " <- ", vapply(
    config, function(value) paste(capture.output(dput(value)), collapse = "\n"), character(1)
  ))
  writeLines(config_lines, file.path(test_project, "config.local.R"))
  alternate_config <- file.path(test_project, "configuration with spaces.R")
  writeLines(config_lines, alternate_config)
  rscript <- file.path(R.home("bin"), "Rscript")
  run_subprocess <- function(script, arguments = character()) {
    previous_directory <- setwd(test_project)
    on.exit(setwd(previous_directory), add = TRUE)
    # Pass active dependency libraries to the fresh R process, including renv.
    previous_library_path <- Sys.getenv("R_LIBS", unset = NA_character_)
    on.exit({
      if (is.na(previous_library_path)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS = previous_library_path)
    }, add = TRUE)
    Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
    output <- suppressWarnings(system2(
      rscript, args = c("--vanilla", shQuote(script), shQuote(arguments)),
      stdout = TRUE, stderr = TRUE
    ))
    status <- attr(output, "status", exact = TRUE)
    if (!is.null(status) && status != 0L) stop(paste(output, collapse = "\n"), call. = FALSE)
    invisible(output)
  }

  direct_cli_output <- file.path(output_parent, "direct core CLI run")
  run_subprocess(file.path(test_project, "R", "01_inventory.R"),
                 c(swedish_file, ppmi_file, direct_cli_output))
  check(file.exists(file.path(direct_cli_output, "REVIEW_feasibility.csv")),
        "The direct core CLI resolves its project and space-containing input paths")
  before <- list.dirs(output_parent, recursive = FALSE, full.names = TRUE)
  run_subprocess(file.path(test_project, "run_step01.R"), alternate_config)
  after_cli <- list.dirs(output_parent, recursive = FALSE, full.names = TRUE)
  check(length(setdiff(after_cli, before)) == 1L, "The saved CLI runner completes once with space-containing paths")
  source_driver <- file.path(test_project, "source runner.R")
  writeLines('source("run_step01.R")', source_driver)
  run_subprocess(source_driver)
  after_source <- list.dirs(output_parent, recursive = FALSE, full.names = TRUE)
  check(length(setdiff(after_source, after_cli)) == 1L, "Sourcing the saved runner completes exactly once")
  runner_outputs <- setdiff(after_source, before)
  check(all(file.exists(file.path(runner_outputs, "REVIEW_feasibility.csv"))),
        "Both saved-runner entry points produce the review report")
  check(identical(input_hashes, tools::md5sum(c(swedish_file, ppmi_file))),
        "All inventory entry points preserve the synthetic source files")
  message("All synthetic inventory checks passed.")
  invisible(TRUE)
}

run_inventory_tests()
