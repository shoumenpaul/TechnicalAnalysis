# RSI with the initial smoother update specified on page 14 of the brief.
rsi <- function(data, period) {
  if (!is.numeric(data) || !is.null(dim(data)) || length(data) == 0L ||
      any(!is.finite(data))) stop("data must be a nonempty finite numeric vector")
  if (length(period) != 1L || !is.numeric(period) || !is.finite(period) ||
      period < 1 || period != floor(period)) stop("period must be a positive integer")
  rsi_values <- rep(NA_real_, length(data))
  if (length(data) <= period) return(rsi_values)
  diff_values <- diff(data)
  gains <- pmax(diff_values, 0)
  losses <- pmax(-diff_values, 0)
  avg_gain <- sum(gains[seq_len(period)]) / period
  avg_loss <- sum(losses[seq_len(period)]) / period
  # Deliberately matches instructor pseudocode: update at period+1 first.
  for (i in (period + 1L):length(data)) {
    avg_gain <- (avg_gain * (period - 1) + gains[i-1L]) / period
    avg_loss <- (avg_loss * (period - 1) + losses[i-1L]) / period
    rsi_values[i] <- if (avg_loss == 0) {
      if (avg_gain == 0) 50 else 100
    } else {
      100 - 100 / (1 + avg_gain / avg_loss)
    }
  }
  return(rsi_values)
}
