# From the TechnicalAnalysis repository root, after adding Assignment_05:
# source("Assignment_05/import_assignment02.R")
# Reuse the A02 importer (quantmod for retrieval ONLY, never for indicators).
source("Assignment_02/01_load_and_statistics.R")
stock_import <- load_stock_data()
print(stock_import$failures)
if (length(stock_import$failures) && NROW(stock_import$failures) > 0L)
  stop("Resolve failed downloads in Assignment 2 before exporting")
print(validate_2025(stock_import))
stocks <- stock_import$data
symbols <- readLines("Assignment_05/data/portfolio.txt")
if (!all(symbols %in% names(stocks))) stop("Missing portfolio symbols")
for (symbol in symbols) {
  d <- stocks[[symbol]]
  stopifnot(nrow(d) == 250L, as.character(min(as.Date(d$Date))) == "2025-01-02",
            as.character(max(as.Date(d$Date))) == "2025-12-31",
            !anyDuplicated(d$Date))
  d <- d[, c("Date","Open","High","Low","Close","Volume")]
  write.csv(d, file.path("Assignment_05/data", paste0(symbol, ".csv")), row.names = FALSE)
}
cat("Exported A02 2025 portfolio; inspect all five CSV files.\n")
