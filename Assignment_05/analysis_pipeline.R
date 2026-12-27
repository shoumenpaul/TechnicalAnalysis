# Base R. Data provenance: use CSV exports from Assignment 2, not the example fixture.
read_ohlcv <- function(path) {
  d <- read.csv(path, stringsAsFactors = FALSE)
  required <- c("Date", "Open", "High", "Low", "Close", "Volume")
  if (!all(required %in% names(d))) stop("CSV needs Date, Open, High, Low, Close, Volume")
  d <- d[,required]
  d$Date <- as.Date(d$Date)
  if (!nrow(d) || anyNA(d$Date) || anyDuplicated(d$Date) ||
      !all(vapply(d[-1L], function(x) is.numeric(x) && all(is.finite(x)), logical(1))))
    stop("Invalid date, duplicate dates, or missing/non-numeric values")
  if (any(d$Open <= 0 | d$Close <= 0 | d$Low <= 0 | d$High <= 0 | d$Volume < 0 |
          d$High < pmax(d$Open,d$Close,d$Low) | d$Low > pmin(d$Open,d$Close,d$High)))
    stop("Invalid OHLCV bounds")
  d[order(d$Date),,drop=FALSE]
}

# Date/source filters; weekly aggregation uses Monday as week start.
filter_market <- function(d, start, end, timeframe = "daily", source = "Close") {
  if (!source %in% c("Open","High","Low","Close","Volume")) stop("Invalid source")
  if (!timeframe %in% c("daily","weekly")) stop("Invalid timeframe")
  start <- as.Date(start); end <- as.Date(end)
  if (length(start)!=1L || length(end)!=1L || is.na(start) || is.na(end) || start > end)
    stop("Invalid date range")
  d <- d[d$Date >= start & d$Date <= end,,drop=FALSE]
  if (!nrow(d)) stop("No observations for requested dates")
  if (timeframe == "weekly") {
    weekday <- as.POSIXlt(d$Date)$wday
    group <- d$Date - ((weekday + 6L) %% 7L)
    split_d <- split(d, group)
    d <- do.call(rbind, lapply(split_d, function(w)
      data.frame(Date=tail(w$Date,1), Open=w$Open[1L], High=max(w$High), Low=min(w$Low),
                 Close=tail(w$Close,1), Volume=sum(w$Volume))))
    rownames(d) <- NULL
  }
  d$Source <- d[[source]]
  d
}

align_right <- function(v,n) {
  if (length(v)>n) stop("Output longer than input")
  c(rep(NA_real_, n-length(v)), v)
}

compute_indicators <- function(d) {
  x <- d$Source; n <- length(x)
  if (n < 20L) stop("At least 20 observations are needed for this example configuration")
  d$SMA_5 <- align_right(sma(x,5),n)
  d$SMA_20 <- align_right(sma(x,20),n)
  d$EMA_12 <- ema(x,12)
  m <- macd(x,12,26,9)
  d$MACD <- m$macd_line; d$Signal <- m$signal_line; d$Histogram <- m$histogram
  d$Rolling_SD_20 <- rep(NA_real_, n)
  d$Regression_Slope <- rep(NA_real_, n)
  d$Regression_Fit <- rep(NA_real_, n)
  for (i in 20:n) {
    d$Rolling_SD_20[i] <- stdev(x[(i-19):i])
    # With length=19, offset=0, the brief's inclusive subset is 20 rows.
    fit <- linreg(x[seq_len(i)],19,0)
    d$Regression_Slope[i] <- fit$slope
    d$Regression_Fit[i] <- tail(fit$predicted_values,1)
  }
  d$RSI_14 <- rsi(x,14)
  sr <- stoch_rsi(x,14,3,3)
  d$Stoch_K <- align_right(sr$k_line,n); d$Stoch_D <- align_right(sr$d_line,n)
  d$Crossover <- crossover(d$SMA_5,d$SMA_20)
  d$Crossunder <- crossunder(d$SMA_5,d$SMA_20)
  # Explicitly no event if either current or preceding average is unavailable.
  eligible <- !is.na(d$SMA_5) & !is.na(d$SMA_20)
  eligible <- eligible & c(FALSE,head(eligible,-1))
  d$Rule <- ifelse(!eligible,"Warm-up",
                   ifelse(d$Crossover=="Up" & d$MACD>d$Signal,"Buy signal",
                          ifelse(d$Crossunder=="True" & d$MACD<d$Signal,"Sell signal","Hold")))
  d$Rule_Filter <- d$RSI_14 >= 30 & d$RSI_14 <= 70 & d$Source > d$SMA_20
  d
}
