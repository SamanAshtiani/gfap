# Invented data only. Run from the project root with
# Rscript --vanilla tests/test_ppmi_repair.R
source("R/02_prepare.R")
source("R/07_ppmi_repair.R")
source("tests/test_prepare.R")

local({
  x <- data.frame(Sex = c("", "", "", "F", "", "", "M"), sex_orient = 1,
    Sex.x.x = c("Male", "Female", "F", "F", "", "0", "F"),
    Sex.y.y = c("M", "", "M", "Female", "", "1", "M"))
  audit <- gfap_auditor(x, "PPMI", seq_len(nrow(x)))
  y <- gfap_ppmi_sex(x, audit)
  stopifnot(identical(y$sex, c("Male", "Female", NA, "Female", NA, NA, NA)),
    identical(y$source[1:4], c("Sex.x.x", "Sex.x.x", "conflict", "Sex")),
    sum(audit$get()$issue_code == "conflicting_sex_versions") == 2L)
  x <- data.frame(Sex = "", Sex.y.y = c("0", "1", "0"), sex_orient = 1)
  y <- gfap_ppmi_sex(x, gfap_auditor(x, "PPMI", 1:3))
  stopifnot(identical(y$sex, c("Code_0","Code_1","Code_0")))
  stamp <- gfap_expand_date_text(c("20220102", "02Jan2022", "2022-01-02 00:00:00"))
  stopifnot(all(gfap_parse_date(stamp)$date == as.Date("2022-01-02")))
  months <- gfap_month_id(c("01/2022","2022-01","Jan2022","01/22","2022-14", NA))
  stopifnot(all(months[1:3] == 2022 * 12), all(is.na(months[4:6])))

  f <- gfap_test_fixtures()
  pp <- f$pp
  pp$Sex.x.x <- pp$Sex
  pp$Sex <- ""
  pp$visit_date.BL[1:4] <- "01/2020"
  pp$visit_date.V04[1:4] <- c("02/2021", "Jan2020", "03/2021", "2021-01")
  pp$Death_Date[3:4] <- c("02/2021","01/2021")
  pp$visit_date.V04[5] <- "SYN_PRIVATE_DATE"
  pp$Sex.x.x[5] <- "SYN_PRIVATE_SEX"
  out <- tempfile("ppmi_sources_")
  dir.create(out)
  on.exit(unlink(out, recursive = TRUE), add = TRUE)
  prepared <- prepare_gfap(f$sw, pp, out_dir = out)
  stopifnot(prepared$ppmi$sex[1] == "Male", prepared$ppmi$sex_source[1] == "Sex.x.x")
  q <- subset(prepared$ppmi_long, score_series == "moca" & visit == "V04")
  stopifnot(q$time[q$source_row == 1L] == 13/12,
    q$time_source[q$source_row == 1L] == "recorded_calendar_month",
    q$time[q$source_row == 2L] == 0,
    !q$visit_usable[q$source_row == 3L],
    q$visit_usable[q$source_row == 4L],
    any(prepared$issues$issue_code == "death_visit_same_month"),
    q$time_source[q$source_row == 5L] == "recorded_YEAR_assumed_elapsed")
  gfap_ppmi_report(pp, prepared, out)
  files <- list.files(file.path(out,"SHARE"), pattern = "^SHARE_ppmi_", full.names = TRUE)
  stopifnot(length(files) == 3L, !any(grepl("SYN_PRIVATE|SYN_PP_|02/2021",
            unlist(lapply(files, readLines, warn = FALSE)))))
  message("PPMI source, sex, clock, partial-death and aggregate disclosure checks passed.")
})
