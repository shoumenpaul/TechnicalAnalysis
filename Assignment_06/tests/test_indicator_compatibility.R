
# ========================================================
# BDA400 - Assignment 6
# Technical Indicator Compatibility Tests
# Student: Shoumen Paul
# ========================================================

# Confirm correct working directory
stopifnot(basename(getwd()) == "Assignment_06")

# Load the Assignment 5 functions
source("indicators/sma.R")
source("indicators/ema.R")
source("indicators/rsi.R")
source("indicators/macd.R")
source("indicators/crossover.R")
source("indicators/crossunder.R")

# Synthetic test data
prices <- c(45, 50, 48, 52, 55, 53)
long_prices <- as.numeric(1:60)

# Test 01: SMA
sma_result <- sma(prices, 3)

stopifnot(
  length(sma_result) == 4,
  abs(sma_result[1] - (45 + 50 + 48) / 3) < 1e-8
)

cat("TC01 - SMA: PASS\n")

# Test 02: EMA
ema_result <- ema(prices, 3)

stopifnot(
  length(ema_result) == length(prices),
  abs(ema_result[2] - 47.5) < 1e-8
)

cat("TC02 - EMA: PASS\n")

# Test 03: RSI
rsi_result <- rsi(long_prices, 14)

stopifnot(
  length(rsi_result) == length(long_prices),
  all(is.na(rsi_result[1:14])),
  all(rsi_result[15:60] == 100)
)

cat("TC03 - RSI: PASS\n")

# Test 04: MACD
macd_result <- macd(long_prices, 12, 26, 9)

stopifnot(
  length(macd_result$macd_line) == 60,
  length(macd_result$signal_line) == 60,
  length(macd_result$histogram) == 60,
  isTRUE(all.equal(
    macd_result$histogram,
    macd_result$macd_line -
      macd_result$signal_line
  ))
)

cat("TC04 - MACD: PASS\n")

# Test 05: Crossover
line1 <- c(49, 50, 51, 50, 49)
line2 <- rep(50, 5)

cross_result <- crossover(line1, line2)

stopifnot(
  length(cross_result) == 5,
  cross_result[3] == "Up",
  cross_result[5] == "Down"
)

cat("TC05 - Crossover: PASS\n")

# Test 06: Crossunder
under_result <- crossunder(line1, line2)

stopifnot(
  length(under_result) == 5,
  under_result[5] == "True"
)

cat("TC06 - Crossunder: PASS\n")

# Test 07: SMA chart alignment
aligned_sma <- c(
  rep(NA_real_, 19),
  sma(long_prices, 20)
)

stopifnot(
  length(aligned_sma) == 60,
  all(is.na(aligned_sma[1:19])),
  aligned_sma[20] == mean(long_prices[1:20])
)

cat("TC07 - SMA chart alignment: PASS\n")

# Final summary
cat("\n====================================\n")
cat("INDICATOR COMPATIBILITY TEST SUMMARY\n")
cat("Total tests: 7\n")
cat("Passed: 7\n")
cat("Failed: 0\n")
cat("Overall result: PASS\n")
cat("====================================\n")
