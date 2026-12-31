# Requires ema.R to be sourced first.
macd <- function(data, short_period, long_period, signal_period) {
  periods <- list(short_period, long_period, signal_period)
  if (any(!vapply(periods, function(p) is.numeric(p) && length(p) == 1L &&
                  is.finite(p) && p >= 1 && p == floor(p), logical(1))))
    stop("periods must be positive integers")
  if (short_period >= long_period) stop("short_period must be less than long_period")
  short_ema <- ema(data, short_period)
  long_ema <- ema(data, long_period)
  macd_line <- short_ema - long_ema
  signal_line <- ema(macd_line, signal_period)
  histogram <- macd_line - signal_line
  result <- list(macd_line = macd_line, signal_line = signal_line, histogram = histogram)
  return(result)
}
