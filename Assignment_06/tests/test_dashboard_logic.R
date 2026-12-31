# BDA400 Assignment 6 - Phase 3 dashboard smoke tests
# Run from Assignment_06: source("tests/test_dashboard_logic.R")
# Uses synthetic data only; no web request, no investment recommendation.

stopifnot(file.exists("app.R"))
app_env <- new.env(parent = globalenv())
source("app.R", local = app_env)
cat("TC01 - app.R loaded without starting a server: PASS\n")

dates <- as.Date("2025-01-01") + 0:59
close <- 100 + rep(c(0, -1, -2, -3, -2, -1, 0, 1, 2, 3, 2, 1), 5)
raw <- data.frame(Date = dates, Open = close - 0.2, High = close + 0.5,
                  Low = close - 0.5, Close = close, Volume = rep(1000, 60))
d <- app_env$validate_ohlcv(raw[60:1, ])
stopifnot(nrow(d) == 60, identical(d$Date, dates), sum(d$Volume) == 60000)
cat("TC02 - Data validation and chronological ordering: PASS\n")

bad <- raw
bad$High[1] <- 1
stopifnot(inherits(try(app_env$validate_ohlcv(bad), silent = TRUE), "try-error"))
cat("TC03 - Invalid OHLCV rejected: PASS\n")

weekly <- app_env$aggregate_bars(d, "Weekly")
monthly <- app_env$aggregate_bars(d, "Monthly")
stopifnot(nrow(weekly) == 9, nrow(monthly) == 3,
          sum(weekly$Volume) == sum(d$Volume),
          sum(monthly$Volume) == sum(d$Volume),
          weekly$Open[1] == d$Open[1],
          weekly$High[1] == max(d$High[1:5]),
          weekly$Low[1] == min(d$Low[1:5]),
          weekly$Close[1] == d$Close[5],
          weekly$Date[1] == d$Date[5])
cat("TC04 - Weekly/monthly OHLCV aggregation: PASS\n")

a <- app_env$calculate_indicators(d, 2, 3, 5, 5, 3, 6, 3)
stopifnot(nrow(a) == nrow(d), is.na(a$SMA_short[1]),
          all(is.na(a$SMA_long[1:2])),
          isTRUE(all.equal(a$SMA_short[2], mean(d$Close[1:2]))),
          all(is.na(a$RSI[1:5])),
          all(a$RSI[6:60] >= 0 & a$RSI[6:60] <= 100),
          isTRUE(all.equal(a$MACD_hist, a$MACD - a$MACD_signal)))
cat("TC05 - Aligned indicators and MACD identity: PASS\n")

# Independently calculate true crossings using adjacent comparisons.
expected <- rep("Warm-up", nrow(a))
for (i in 4:nrow(a)) {
  before <- a$SMA_short[i-1] - a$SMA_long[i-1]
  now <- a$SMA_short[i] - a$SMA_long[i]
  expected[i] <- if (before <= 0 && now > 0) "Buy" else
    if (before >= 0 && now < 0) "Sell" else "Hold"
}
stopifnot(identical(a$Signal, expected), any(a$Signal == "Buy"),
          any(a$Signal == "Sell"), any(a$Signal == "Hold"))
cat("TC06 - True crossover labels and warm-up: PASS\n")

small <- app_env$calculate_indicators(d[1:4, ], 20, 50, 12, 14, 12, 26, 9)
stopifnot(nrow(small) == 4, all(is.na(small$SMA_long)),
          all(is.na(small$RSI)), all(is.na(small$MACD)),
          all(small$Signal == "Warm-up"))
cat("TC07 - Insufficient history handled: PASS\n")

for (type in c("Line", "Candlestick", "Area")) {
  p <- app_env$price_plot(a, type, c("MA", "EMA"), TRUE, FALSE, 2, 3, 5)
  built <- plotly::plotly_build(plotly::ggplotly(p))
  stopifnot(inherits(built, "plotly"), length(built$x$data) > 0)
  cat("TC08 -", type, "chart conversion: PASS\n")
}
panels <- list(plotly::ggplotly(app_env$price_plot(a, "Line", "MA", TRUE, FALSE, 2, 3, 5)),
               plotly::ggplotly(app_env$rsi_plot(a, 5)),
               plotly::ggplotly(app_env$macd_plot(a)))
combined <- plotly::plotly_build(plotly::subplot(panels, nrows = 3, shareX = TRUE,
                                                heights = c(0.56, 0.22, 0.22)))
stopifnot(inherits(combined, "plotly"), length(combined$x$data) >= 3)
cat("TC09 - RSI/MACD synchronized subplot conversion: PASS\n")

cat("\nPhase 3 smoke tests: all 9 groups passed.\n")
cat("Live Yahoo retrieval and Shiny UI interaction still require local verification.\n")
