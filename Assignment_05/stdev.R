# Population standard deviation (divisor n as required, not R sd()'s n-1).
stdev <- function(data) {
  if (!is.numeric(data) || !is.null(dim(data)) || length(data) == 0L ||
      any(!is.finite(data))) stop("data must be a nonempty finite numeric vector")
  mean_value <- sum(data) / length(data)
  diff_values <- data - mean_value
  squared_diff <- diff_values^2
  variance <- sum(squared_diff) / length(data)
  standard_deviation <- sqrt(variance)
  return(standard_deviation)
}
