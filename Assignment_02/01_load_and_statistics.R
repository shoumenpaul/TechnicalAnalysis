# BDA400 A02 | Shoumen Paul | Phases 6 and 7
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

# Phase 7 - Daily closing prices in USD. Run from the project root.
# Source this script and run phase7 <- run_phase7(stock_import).
# If starting fresh, first run stock_import <- load_stock_data() after sourcing.

calculate_statistics <- function(d, window = 20L) {
  stopifnot(is.data.frame(d), all(c("Date","Close") %in% names(d)),
            inherits(d$Date, "Date"), !anyNA(d$Date),
            !is.unsorted(d$Date, strictly = TRUE),
            is.numeric(d$Close), all(is.finite(d$Close)), all(d$Close > 0),
            length(window) == 1L, is.numeric(window), is.finite(window),
            window >= 2, window <= nrow(d), window == floor(window))
  # Normalize Yahoo floating-point prices to the quoted cent for all measures.
  x <- round(d$Close, 2)
  n <- length(x)
  prices <- sort(unique(x))
  counts <- tabulate(match(x, prices))
  frequency <- max(counts)
  modes <- if (frequency == 1L) numeric(0) else prices[counts == frequency]
  label <- if (!length(modes)) "No repeat" else paste(sprintf("%.2f", modes), collapse=", ")
  # Trailing equal weights include the current observation. No future data.
  sma <- as.numeric(stats::filter(x, rep(1/window, window), sides=1))
  summary <- data.frame(N=n, Mean=mean(x), Median=median(x), Mode=label,
                        Frequency=frequency, SD=sd(x), Min=min(x), Max=max(x),
                        LastSMA=tail(sma, 1))
  list(summary=summary, daily=data.frame(Date=d$Date, Close=x, SMA=sma),
       modes=modes, window=window)
}

# Independent checks use integer cents, sorted positions and direct window sums.
verify_statistics <- function(d, result, window) {
  cents <- round(d$Close * 100)
  n <- length(cents)
  sorted <- sort(cents)
  midpoint <- mean(sorted[c(floor((n+1)/2), ceiling((n+1)/2))])
  avg <- sum(cents)/n
  sample_sd <- sqrt(sum((cents-avg)^2)/(n-1))
  freq <- table(cents)
  winners <- if (max(freq)==1) numeric(0) else
    sort(as.numeric(names(freq)[freq==max(freq)])/100)
  reference <- rep(NA_real_, n)
  for (i in seq.int(window, n))
    reference[i] <- sum(cents[(i-window+1):i])/(100*window)
  same <- function(a,b) isTRUE(all.equal(as.numeric(a), as.numeric(b), tolerance=1e-9))
  z <- result$summary
  data.frame(N=z$N==n, Dates=same(result$daily$Date,d$Date),
             Close=same(result$daily$Close,cents/100), Mean=same(z$Mean,avg/100),
             Median=same(z$Median,midpoint/100),
             Mode=same(result$modes,winners) && z$Frequency==max(freq),
             SD=same(z$SD,sample_sd/100),
             Bounds=same(c(z$Min,z$Max),range(cents)/100),
             SMA=result$window==window && same(result$daily$SMA,reference) &&
               same(z$LastSMA,tail(reference,1)))
}

run_phase7 <- function(stock_import, window=20L) {
  report <- validate_2025(stock_import)
  stopifnot(all(report$Passed), length(stock_import$failures)==0L,
            length(stock_import$data)==5L)
  stocks <- stock_import$data[report$Symbol]
  results <- lapply(stocks, calculate_statistics, window=window)
  combine <- function(rows) {
    out <- do.call(rbind, rows)
    rownames(out) <- NULL
    data.frame(Symbol=names(stocks), out)
  }
  summary <- combine(lapply(results, function(r) r$summary))
  checks <- combine(lapply(names(stocks), function(s)
    verify_statistics(stocks[[s]], results[[s]], window)))
  print(checks, row.names=FALSE)
  if (!all(as.matrix(checks[-1]))) stop("Review FALSE checks before reporting.")
  list(summary=summary, stocks=results, checks=checks, window=window)
}

# Display rounded values while preserving full precision in phase7.
show_phase7 <- function(phase7) {
  tab <- phase7$summary
  for (key in c("Mean","Median","SD","Min","Max","LastSMA"))
    tab[[key]] <- sprintf("%.2f", tab[[key]])
  print(tab[c("Symbol","N","Mean","Median","SD","Min","Max","LastSMA")], row.names=FALSE)
  print(tab[c("Symbol","Mode","Frequency")], row.names=FALSE)
  invisible(tab)
}

