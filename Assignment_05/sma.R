# Simple Moving Average (SMA); returns n-period+1 values, no leading padding.
sma <- function(data, period) {
  if (!is.numeric(data) || !is.null(dim(data)) || any(is.infinite(data)))
    stop("data must be a numeric vector without infinite values")
  if (length(period) != 1L || !is.numeric(period) || !is.finite(period) ||
      period < 1 || period != floor(period)) stop("period must be a positive integer")
  if (length(data) < period)
    stop("Data length should be greater than or equal to the period")
  sma_values <- numeric(length(data) - period + 1L)
  for (i in seq_along(sma_values)) {
    current_window <- data[i:(i + period - 1L)]
    # Missing values propagate to their window (necessary for RSI warm-up).
    sma_values[i] <- sum(current_window) / period
  }
  return(sma_values)
}
