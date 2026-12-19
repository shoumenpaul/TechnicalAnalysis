# BDA400 A02 | Shoumen Paul | Phase 6
# Source this file from TechnicalAnalysis.Rproj, then use the Console.
# The functions make no changes to portfolio.txt or to GitHub.

read_portfolio <- function(path = "Assignment_02/portfolio.txt") {
  if (!file.exists(path)) stop("Missing ", path, ". Open TechnicalAnalysis.Rproj.")
  raw <- toupper(trimws(readLines(path, warn = FALSE)))
  symbols <- raw[nzchar(raw)]
  if (!length(symbols)) stop("Portfolio contains no symbols.")
  if (anyDuplicated(symbols)) message("Repeated symbols will be downloaded once.")
  unique(symbols)
}

# Request one symbol at a time. Yahoo's upper date boundary is exclusive.
fetch_yahoo <- function(symbol, start, end) {
  if (!requireNamespace("quantmod", quietly = TRUE)) stop("Install quantmod.")
  x <- quantmod::getSymbols(symbol, src = "yahoo", from = start,
                            to = end + 1L, periodicity = "daily",
                            auto.assign = FALSE)
  # Preserve the time index before converting xts to a regular data frame.
  data.frame(Date = as.Date(zoo::index(x)),
             Open = as.numeric(quantmod::Op(x)),
             High = as.numeric(quantmod::Hi(x)),
             Low = as.numeric(quantmod::Lo(x)),
             Close = as.numeric(quantmod::Cl(x)),
             Volume = as.numeric(quantmod::Vo(x)),
             Adjusted = as.numeric(quantmod::Ad(x)))
}

load_stock_data <- function(path = "Assignment_02/portfolio.txt",
                            from = "2025-01-01", to = "2025-12-31",
                            previous = NULL, fetch = fetch_yahoo) {
  symbols <- read_portfolio(path)
  start <- as.Date(from)
  end <- as.Date(to)
  if (is.na(start) || is.na(end) || start > end) stop("Invalid date range.")
  frames <- list()
  failures <- character()
  if (!is.null(previous)) {
    if (!identical(previous$period, c(start, end))) stop("Retry dates changed.")
    frames <- previous$data[intersect(symbols, names(previous$data))]
  }
  fields <- c("Date","Open","High","Low","Close","Volume","Adjusted")
  for (s in setdiff(symbols, names(frames))) {
    message("Requesting ", s)
    d <- tryCatch({
      z <- fetch(s, start, end)
      if (!is.data.frame(z) || !all(fields %in% names(z))) stop("Missing columns.")
      if (!inherits(z$Date, "Date") || anyNA(z$Date)) stop("Invalid dates.")
      z <- z[z$Date >= start & z$Date <= end, fields, drop = FALSE]
      if (!nrow(z)) stop("No data in requested period.")
      if (anyDuplicated(z$Date)) stop("Duplicate dates.")
      if (!all(vapply(z[-1], is.numeric, logical(1)))) stop("Non-numeric prices or volume.")
      z <- z[order(z$Date), ]
      rownames(z) <- NULL
      z
    }, error = function(e) e)
    if (inherits(d, "error")) {
      failures[s] <- conditionMessage(d)
      message(s, " failed: ", failures[s])
    } else {
      frames[[s]] <- d
      message(s, ": ", nrow(d), " rows, ", sum(is.na(d)), " missing cells.")
    }
  }
  frames <- frames[intersect(symbols, names(frames))]
  message(length(frames), " of ", length(symbols), " symbols imported.")
  list(data = frames, failures = failures, symbols = symbols, period = c(start, end))
}

# Scheduled full market closures for this US equity portfolio in 2025.
# Include January 9 (national day of mourning). Early closes are trading days.
sessions_2025 <- function() {
  days <- seq(as.Date("2025-01-01"), as.Date("2025-12-31"), by = "day")
  closed <- as.Date(paste0("2025-", c("01-01","01-09","01-20","02-17","04-18",
                                     "05-26","06-19","07-04","09-01","11-27","12-25")))
  days[as.POSIXlt(days)$wday %in% 1:5 & !days %in% closed]
}

# Checks for the five planned 2025 stocks. Keep suspect data visible for review.
validate_2025 <- function(result) {
  expected <- c("AAPL","MSFT","GOOGL","AMZN","NVDA")
  calendar <- sessions_2025()
  if (!setequal(result$symbols, expected)) stop("Review the five portfolio symbols.")
  checks <- lapply(expected, function(s) {
    d <- result$data[[s]]
    if (is.null(d)) return(data.frame(Symbol=s, Rows=0L, First=NA_character_,
      Last=NA_character_, Missing=NA_integer_, DatesOK=FALSE, ValuesOK=FALSE))
    prices <- as.matrix(d[c("Open","High","Low","Close","Adjusted")])
    valid <- all(is.finite(prices) & prices > 0) &&
      all(is.finite(d$Volume) & d$Volume >= 0) &&
      all(d$Low <= pmin(d$Open,d$Close) & d$High >= pmax(d$Open,d$Close))
    data.frame(Symbol=s, Rows=nrow(d), First=as.character(min(d$Date)),
      Last=as.character(max(d$Date)), Missing=sum(is.na(d)),
      DatesOK=identical(as.numeric(d$Date), as.numeric(calendar)), ValuesOK=valid)
  })
  report <- do.call(rbind, checks)
  report$Passed <- report$DatesOK & report$ValuesOK & report$Missing == 0
  report
}

# Phase 7 will add calculate_statistics() below.
