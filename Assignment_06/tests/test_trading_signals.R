# BDA400 A06 - Phase 4 independent trading signal verification
# Student: Shoumen Paul | CDI College
# Run from Assignment_06: source("tests/test_trading_signals.R")
# Input: untouched AAPL daily CSV exported with SMA periods 20 and 50.
# This script intentionally does NOT source app.R or Assignment 5 indicators.

path <- "data/AAPL_daily_indicators.csv"
if (!file.exists(path)) stop("Export AAPL Daily with SMA 20/50, and save as ", path)

d <- read.csv(path, stringsAsFactors = FALSE, na.strings = c("", "NA"))
required <- c("Date", "Close", "SMA_short", "SMA_long", "Signal",
              "Symbol", "Data_source", "Timeframe")
stopifnot(all(required %in% names(d)))
d$Date <- as.Date(d$Date, format = "%Y-%m-%d")
n <- nrow(d)
short <- 20L
long <- 50L
tol <- 1e-7

stopifnot(n == 250L, !anyNA(d$Date), !anyDuplicated(d$Date),
          all(diff(d$Date) > 0), min(d$Date) == as.Date("2025-01-02"),
          max(d$Date) == as.Date("2025-12-31"),
          all(d$Symbol == "AAPL"), all(d$Timeframe == "Daily"),
          all(d$Data_source == "Yahoo Finance"),
          is.numeric(d$Close), all(is.finite(d$Close)), all(d$Close > 0),
          is.numeric(d$SMA_short), is.numeric(d$SMA_long),
          !anyNA(d$Signal),
          all(d$Signal %in% c("Buy", "Sell", "Hold", "Warm-up")))
cat("TC01 - Export provenance, date range and 250 rows: PASS\n")

# Independent calculation by explicit trailing-window summation.
# No calls to sma(), crossover(), crossunder(), or the dashboard code.
window_sums <- function(prices, period) {
  result <- rep(NA_real_, length(prices))
  if (length(prices) >= period) {
    for (i in seq.int(period, length(prices))) {
      result[i] <- sum(prices[seq.int(i - period + 1L, i)])
    }
  }
  result
}
sum20 <- window_sums(d$Close, short)
sum50 <- window_sums(d$Close, long)
s20 <- sum20 / short
s50 <- sum50 / long

numeric_match <- function(actual, reference) {
  (is.na(actual) & is.na(reference)) |
    (!is.na(actual) & !is.na(reference) & abs(actual - reference) <= tol)
}
short_ok <- numeric_match(d$SMA_short, s20)
long_ok <- numeric_match(d$SMA_long, s50)
stopifnot(length(short_ok) == n, all(short_ok))
cat("TC02 - Independent SMA20 matches every row: PASS\n")
stopifnot(length(long_ok) == n, all(long_ok))
cat("TC03 - Independent SMA50 matches every row: PASS\n")

# Direct comparisons use the previous and current differences.
expected <- rep("Warm-up", n)
for (i in 2:n) {
  prev <- s20[i-1L] - s50[i-1L]
  now <- s20[i] - s50[i]
  if (is.finite(prev) && is.finite(now)) {
    expected[i] <- if (prev <= 0 && now > 0) "Buy" else
      if (prev >= 0 && now < 0) "Sell" else "Hold"
  }
}
matched <- d$Signal == expected
stopifnot(all(expected[1:50] == "Warm-up"),
          all(expected[51:n] != "Warm-up"))
cat("TC04 - Warm-up and first eligible comparison: PASS\n")

detail <- data.frame(Date = d$Date, Close = d$Close,
                     Dashboard_SMA20 = d$SMA_short, Independent_SMA20 = s20,
                     Dashboard_SMA50 = d$SMA_long, Independent_SMA50 = s50,
                     Previous_Difference = c(NA_real_, head(s20 - s50, -1)),
                     Current_Difference = s20 - s50,
                     Dashboard_Signal = d$Signal, Independent_Signal = expected,
                     SMA20_Match = short_ok, SMA50_Match = long_ok,
                     Signal_Match = matched)
dir.create("tests", showWarnings = FALSE)
write.csv(detail, "tests/Phase4_Signal_Verification.csv", row.names = FALSE, na = "")
if (!all(matched)) print(detail[!matched, ])
stopifnot(all(matched))
cat("TC05 - All 250 dashboard signal labels match independently: PASS\n")

labels <- c("Buy", "Sell", "Hold", "Warm-up")
observed <- as.integer(table(factor(d$Signal, levels = labels)))
reference <- as.integer(table(factor(expected, levels = labels)))
baseline <- c(2L, 1L, 197L, 50L)
counts <- data.frame(Signal = labels, Dashboard = observed, Independent = reference,
                     Phase3_Expected = baseline,
                     Match = observed == reference & reference == baseline)
cat("\nSIGNAL COUNT RECONCILIATION\n")
print(counts, row.names = FALSE)
write.csv(counts, "tests/Phase4_Signal_Counts.csv", row.names = FALSE)
stopifnot(sum(observed) == n, all(counts$Match))
cat("TC06 - Counts reconcile to the verified dashboard baseline: PASS\n")

# All crossover events, plus warm-up boundary and one genuine Hold bar.
events <- which(expected %in% c("Buy", "Sell"))
hold <- which(expected == "Hold")[1]
rows <- sort(unique(c(50L, 51L, hold, events)))
spot <- data.frame(
  Date = d$Date[rows],
  Previous_Date = d$Date[rows - 1L],
  Previous_SMA20 = s20[rows - 1L], Previous_SMA50 = s50[rows - 1L],
  Sum_Last20 = sum20[rows], SMA20 = s20[rows],
  Sum_Last50 = sum50[rows], SMA50 = s50[rows],
  Previous_Difference = (s20 - s50)[rows - 1L],
  Current_Difference = (s20 - s50)[rows],
  Expected_Signal = expected[rows], Actual_Signal = d$Signal[rows],
  Match = matched[rows]
)
write.csv(spot, "tests/Phase4_Signal_Spot_Checks.csv", row.names = FALSE, na = "")
cat("\nCROSSOVER EVENT DATES AND NUMERICAL SPOT CHECKS\n")
print(spot[, c("Date", "Previous_Difference", "Current_Difference",
               "Expected_Signal", "Actual_Signal", "Match")],
      row.names = FALSE, digits = 9)
stopifnot(length(events) == 3L, all(spot$Match))
cat("TC07 - Event and boundary spot checks: PASS\n")

cat("\nPHASE 4 INDEPENDENT VERIFICATION\n")
cat("7/7 test groups passed; 250/250 signal classifications matched.\n")
cat("Evidence CSVs written to tests/.\n")
cat("Chart marker visibility still requires dashboard inspection.\n")
