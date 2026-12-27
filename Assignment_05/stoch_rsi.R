# Requires rsi.R and sma.R. Uses the full valid RSI range as in page 15.
# This full-series normalization is descriptive, not a causal trading signal.
stoch_rsi <- function(data, period, k_period, d_period) {
  for (p in list(k_period, d_period)) {
    if (length(p) != 1L || !is.numeric(p) || !is.finite(p) ||
        p < 1 || p != floor(p)) stop("k_period and d_period must be positive integers")
  }
  rsi_values <- rsi(data, period)
  k_values <- rep(NA_real_, length(rsi_values))
  valid <- is.finite(rsi_values)
  if (any(valid)) {
    min_rsi <- min(rsi_values[valid])
    max_rsi <- max(rsi_values[valid])
    if (max_rsi > min_rsi)
      k_values[valid] <- (rsi_values[valid] - min_rsi) / (max_rsi - min_rsi)
    # A zero range is undefined; leave NA rather than divide by zero.
  }
  k_line <- if (length(k_values) >= k_period) sma(k_values, k_period) else numeric(0)
  d_line <- if (length(k_line) >= d_period) sma(k_line, d_period) else numeric(0)
  result <- list(k_line = k_line, d_line = d_line)
  return(result)
}
