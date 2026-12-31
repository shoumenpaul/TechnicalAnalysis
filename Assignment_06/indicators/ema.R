# Exponential Moving Average (EMA); starts with the first observation.
ema <- function(data, period) {
  if (!is.numeric(data) || !is.null(dim(data)) || length(data) == 0L ||
      any(!is.finite(data))) stop("data must be a nonempty finite numeric vector")
  if (length(period) != 1L || !is.numeric(period) || !is.finite(period) ||
      period < 1 || period != floor(period)) stop("period must be a positive integer")
  multiplier <- 2 / (period + 1)
  ema_values <- numeric(length(data))
  ema_values[1L] <- data[1L]
  if (length(data) > 1L) {
    for (i in 2:length(data)) {
      ema_values[i] <- (data[i] - ema_values[i-1L]) * multiplier + ema_values[i-1L]
    }
  }
  return(ema_values)
}
