# Prepare or restore the project's R packages. This script reads no study data.
# RStudio: open gfap.Rproj, open this file, then click Source.
# Terminal: Rscript --vanilla setup.R

setup_project <- function(project_dir = getwd()) {
  project_dir <- normalizePath(project_dir, winslash = "/", mustWork = TRUE)
  if (!file.exists(file.path(project_dir, "gfap.Rproj"))) {
    stop("Open gfap.Rproj before sourcing setup.R, or run it from the project root.")
  }
  options(repos = c(CRAN = "https://cloud.r-project.org"))
  activation_file <- file.path(project_dir, "renv", "activate.R")
  had_lockfile <- file.exists(file.path(project_dir, "renv.lock"))

  # An existing project pins renv through its activation script. On the first
  # setup, install renv if necessary and create an isolated project library.
  if (file.exists(activation_file)) source(activation_file)
  if (!requireNamespace("renv", quietly = TRUE)) {
    install.packages("renv", repos = getOption("repos"))
  }
  if (!file.exists(activation_file)) {
    renv::init(project = project_dir, bare = TRUE, restart = FALSE)
  }
  if (had_lockfile) renv::restore(project = project_dir, prompt = FALSE)

  # Inspect this project's library, rather than accepting a different package
  # version from a user's global library. Explicit packages keep the snapshot
  # limited to dependencies needed by the current milestone.
  required_packages <- c("haven")
  project_library <- renv::paths$library(project = project_dir)
  installed <- rownames(utils::installed.packages(lib.loc = project_library))
  missing_packages <- setdiff(required_packages, installed)
  if (length(missing_packages)) {
    renv::install(missing_packages, project = project_dir, prompt = FALSE)
  }
  if (!had_lockfile || length(missing_packages)) {
    renv::snapshot(
      project = project_dir, packages = c("renv", required_packages),
      update = TRUE, prompt = FALSE
    )
  }
  if (!requireNamespace("haven", quietly = TRUE)) stop("Setup did not make haven available.")
  message("Setup complete: R ", getRversion(), "; haven ", utils::packageVersion("haven"),
          "; renv ", utils::packageVersion("renv"), ".")
  message("Dependency versions recorded in renv.lock. Next open tests/test_inventory.R and click Source.")
  invisible(project_dir)
}

setup_project()
