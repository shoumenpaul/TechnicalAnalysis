# Character output matches page 19 pseudocode: "None", "True", "False".
crossunder <- function(arr1, arr2) {
  if (length(arr1) != length(arr2)) stop("Both arrays should have the same length")
  if (!is.numeric(arr1) || !is.numeric(arr2) || !is.null(dim(arr1)) ||
      !is.null(dim(arr2)) || any(is.infinite(arr1)) || any(is.infinite(arr2)))
    stop("Both arrays must be numeric vectors without infinite values")
  crossunder_signals <- rep("False", length(arr1))
  if (length(arr1)) crossunder_signals[1L] <- "None"
  if (length(arr1) > 1L) for (i in 2:length(arr1)) {
    if (anyNA(c(arr1[i-1L],arr1[i],arr2[i-1L],arr2[i]))) next
    if (arr1[i] < arr2[i] && arr1[i-1L] >= arr2[i-1L])
      crossunder_signals[i] <- "True"
  }
  return(crossunder_signals)
}
