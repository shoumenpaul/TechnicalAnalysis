
# ============================================================
# BDA400 - Assignment 6
# Phase 5: Final Project Verification
# Student: Shoumen Paul
# Institution: CDI College
# ============================================================

cat("========================================\n")
cat("PHASE 5 - FINAL PROJECT VERIFICATION\n")
cat("========================================\n\n")

results <- data.frame(
  Test_ID = character(),
  Description = character(),
  Status = character(),
  stringsAsFactors = FALSE
)

check <- function(id, description, condition) {
  
  status <- if (isTRUE(condition)) "PASS" else "FAIL"
  
  results <<- rbind(
    results,
    data.frame(
      Test_ID = id,
      Description = description,
      Status = status
    )
  )
  
  cat(id, "-", description, ":", status, "\n")
}

syntax_ok <- function(path) {
  tryCatch({
    parse(file = path)
    TRUE
  }, error = function(e) FALSE)
}

# ------------------------------------------------------------
# 1. Project structure
# ------------------------------------------------------------

check("P5-T01", "Dashboard script exists",
      file.exists("app.R"))

check("P5-T02", "Dashboard syntax is valid",
      syntax_ok("app.R"))

check("P5-T03", "Data directory exists",
      dir.exists("data"))

check("P5-T04", "Indicator directory exists",
      dir.exists("indicators"))

check("P5-T05", "Tests directory exists",
      dir.exists("tests"))

check("P5-T06", "Documentation directory exists",
      dir.exists("documentation"))

check("P5-T07", "Screenshot directory exists",
      dir.exists("Screenshots"))

# ------------------------------------------------------------
# 2. Verified baseline dataset
# ------------------------------------------------------------

data_path <- "data/AAPL_daily_indicators.csv"

check("P5-T08", "Baseline CSV exists",
      file.exists(data_path))

d <- tryCatch(
  read.csv(data_path),
  error = function(e) NULL
)

check("P5-T09", "Dataset contains 250 rows",
      nrow(d) == 250)

check("P5-T10", "Dataset contains 17 columns",
      ncol(d) == 17)

check("P5-T11", "SMA20 initialization",
      !is.null(d$SMA_short) &&
        sum(is.na(d$SMA_short)) == 19)

check("P5-T12", "SMA50 initialization",
      !is.null(d$SMA_long) &&
        sum(is.na(d$SMA_long)) == 49)

check("P5-T13", "RSI14 initialization",
      !is.null(d$RSI) &&
        sum(is.na(d$RSI)) == 14)

# ------------------------------------------------------------
# 3. Trading signal reconciliation
# ------------------------------------------------------------

expected <- c(
  Buy = 2L,
  Sell = 1L,
  Hold = 197L,
  "Warm-up" = 50L
)

observed <- table(
  factor(d$Signal, levels = names(expected))
)

check("P5-T14", "Signal counts match baseline",
      all(as.integer(observed) == expected))

check("P5-T15", "All 250 signals accounted for",
      sum(observed) == 250)

# ------------------------------------------------------------
# 4. Phase 4 evidence files
# ------------------------------------------------------------

check("P5-T16", "Independent test script exists",
      file.exists("tests/test_trading_signals.R"))

check("P5-T17", "Signal count evidence exists",
      file.exists("tests/Phase4_Signal_Counts.csv"))

check("P5-T18", "Numerical spot-check evidence exists",
      file.exists("tests/Phase4_Signal_Spot_Checks.csv"))

# ------------------------------------------------------------
# 5. Indicator script syntax
# ------------------------------------------------------------

indicator_files <- list.files(
  "indicators",
  pattern = "\\.[rR]$",
  recursive = TRUE,
  full.names = TRUE
)

check("P5-T19", "Indicator scripts available",
      length(indicator_files) > 0)

check("P5-T20", "All indicator scripts parse",
      length(indicator_files) > 0 &&
        all(vapply(
          indicator_files,
          syntax_ok,
          logical(1)
        )))

# ------------------------------------------------------------
# 6. Screenshot evidence
# ------------------------------------------------------------

screenshots <- list.files(
  "Screenshots",
  pattern = "\\.(png|jpg|jpeg|webp)$",
  ignore.case = TRUE
)

check("P5-T21", "Buy/Sell screenshot exists",
      any(grepl("^P04_S09_", screenshots)))

check("P5-T22", "Disabled annotation screenshot exists",
      any(grepl("^P04_S10_", screenshots)))

check("P5-T23", "Hold annotation screenshot exists",
      any(grepl("^P04_S11_", screenshots)))

# ------------------------------------------------------------
# 7. Required R packages
# ------------------------------------------------------------

packages <- c("shiny", "ggplot2", "quantmod")

package_status <- vapply(
  packages,
  requireNamespace,
  logical(1),
  quietly = TRUE
)

check("P5-T24", "Core required packages available",
      all(package_status))

# ------------------------------------------------------------
# 8. Save verification results
# ------------------------------------------------------------

dir.create(
  "documentation",
  showWarnings = FALSE
)

write.csv(
  results,
  "documentation/Phase5_Verification_Summary.csv",
  row.names = FALSE
)

cat("\n========================================\n")
cat("FINAL PROJECT VERIFICATION SUMMARY\n")
cat("========================================\n")

print(results, row.names = FALSE)

cat("\nTotal checks:", nrow(results), "\n")
cat("Passed:", sum(results$Status == "PASS"), "\n")
cat("Failed:", sum(results$Status == "FAIL"), "\n")

cat("\nSignal counts:\n")
print(observed)

cat("\nOverall status:",
    if (all(results$Status == "PASS"))
      "PASS" else "REVIEW REQUIRED",
    "\n")

cat("\nResults saved to:\n")
cat("documentation/Phase5_Verification_Summary.csv\n")

# Documentation quality, clean-session runtime,
# complete dependency checks and GitHub access
# require separate verification.
