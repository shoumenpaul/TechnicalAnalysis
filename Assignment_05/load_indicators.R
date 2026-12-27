# Run from Assignment_05, or call load_indicators("Assignment_05").
load_indicators <- function(directory = ".", envir = parent.frame()) {
  files <- c("sma.R", "ema.R", "macd.R", "stdev.R", "linreg.R",
             "rsi.R", "stoch_rsi.R", "crossover.R", "crossunder.R")
  for (file in files) sys.source(file.path(directory, file), envir = envir)
  invisible(files)
}
