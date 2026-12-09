# Run the inventory from the project root.
# RStudio: open gfap.Rproj, open this file, then click Source.
# Terminal: Rscript --vanilla run_step01.R
# Optional terminal argument: path to a different local configuration file.

run_step01 <- function(project_dir = getwd(),
                       config_file = file.path(project_dir, "config.local.R")) {
  project_dir <- normalizePath(project_dir, winslash = "/", mustWork = TRUE)
  script_file <- file.path(project_dir, "R", "01_inventory.R")
  if (!file.exists(script_file)) {
    stop("Cannot find R/01_inventory.R. Open gfap.Rproj before sourcing this runner.")
  }
  if (!file.exists(config_file)) {
    stop("Open config.example.R, use Save As to create config.local.R, and edit the two dataset paths.")
  }

  # --vanilla intentionally skips .Rprofile; activate the same project library
  # explicitly so the terminal and RStudio use the recorded dependencies.
  activation_file <- file.path(project_dir, "renv", "activate.R")
  if (file.exists(activation_file)) source(activation_file)
  if (!requireNamespace("haven", quietly = TRUE)) {
    stop("The package 'haven' is unavailable. Open setup.R and click Source first.")
  }

  # A separate environment keeps local configuration out of the analysis
  # functions. The template uses only ordinary base-R path operations.
  config <- new.env(parent = baseenv())
  sys.source(config_file, envir = config)
  required <- c("swedish_file", "ppmi_file", "output_parent")
  for (name in required) {
    if (!exists(name, envir = config, inherits = FALSE)) {
      stop("Configuration is missing: ", name)
    }
    value <- config[[name]]
    if (!is.character(value) || length(value) != 1L || is.na(value) || !nzchar(value)) {
      stop("Configuration entry ", name, " must contain one quoted path.")
    }
    config[[name]] <- path.expand(value)
  }
  for (name in c("swedish_file", "ppmi_file")) {
    if (!file.exists(config[[name]])) {
      stop("Dataset not found. Correct ", name, " in config.local.R.")
    }
  }
  if (!dir.exists(config$output_parent)) {
    stop("output_parent must be an existing private directory. Correct config.local.R.")
  }

  # A unique suffix prevents two runs in the same second from colliding.
  output_dir <- tempfile(
    pattern = paste0("gfap_audit_01_", format(Sys.time(), "%Y%m%d_%H%M%S"), "_"),
    tmpdir = normalizePath(config$output_parent, winslash = "/", mustWork = TRUE)
  )
  inventory <- new.env(parent = globalenv())
  sys.source(script_file, envir = inventory)
  completed_dir <- inventory$main(
    c(config$swedish_file, config$ppmi_file, output_dir),
    project_dir = project_dir
  )
  message("Completed inventory folder: ", completed_dir)
  invisible(completed_dir)
}

# Both interfaces call the same function. The source editor needs no Console
# variables, file chooser, copied orchestration code or header-version check.
if (sys.nframe() == 0L) {
  cli_args <- commandArgs(trailingOnly = TRUE)
  if (length(cli_args) > 1L) stop("Usage: Rscript --vanilla run_step01.R [CONFIG_FILE]")
  if (length(cli_args) == 1L) run_step01(config_file = cli_args[[1]]) else run_step01()
} else {
  run_step01()
}
