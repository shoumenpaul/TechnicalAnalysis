# Run from Assignment_05 in RStudio; example fixture is opt-in, never a substitute.
source("load_indicators.R")
load_indicators()
source("analysis_pipeline.R")
run_analysis <- function(start = "2025-01-01", end = "2025-12-31",
                         timeframe = "daily", source = "Close", demo = FALSE) {
  symbols <- if (demo) c("DEMO_A","DEMO_B") else readLines("data/portfolio.txt")
  data_dir <- if (demo) "data/demo" else "data"
  results <- list()
  for (symbol in symbols) {
    path <- file.path(data_dir,paste0(symbol,".csv"))
    if (!file.exists(path)) stop("Missing data: ",path,". Export Assignment 2 data or use demo=TRUE.")
    raw <- read_ohlcv(path)
    d <- compute_indicators(filter_market(raw,start,end,timeframe,source))
    d$Symbol <- symbol
    results[[symbol]] <- d
  }
  dir.create("outputs",showWarnings=FALSE)
  prefix <- if (demo) "DEMO" else "MARKET"
  combined <- do.call(rbind, results); rownames(combined) <- NULL
  tag <- paste(prefix,start,end,timeframe,source,sep="_")
  write.csv(combined,file.path("outputs",paste0(tag,"_indicators.csv")),row.names=FALSE)
  signals <- combined[combined$Rule %in% c("Buy signal","Sell signal"),]
  write.csv(signals,file.path("outputs",paste0(tag,"_signals.csv")),row.names=FALSE)
  filtered <- combined[which(combined$Rule_Filter %in% TRUE),]
  write.csv(filtered,file.path("outputs",paste0(tag,"_filtered.csv")),row.names=FALSE)
  grDevices::pdf(file.path("outputs",paste0(tag,"_charts.pdf")),width=10,height=8)
  on.exit(grDevices::dev.off(),add=TRUE)
  for (symbol in symbols) {
    d <- results[[symbol]]
    par(mfrow=c(3,1),mar=c(3.5,4,2.5,1))
    plot(d$Date,d$Source,type="l",main=paste(symbol,source,"SMA"),ylab=source,xlab="")
    lines(d$Date,d$SMA_5,col="steelblue"); lines(d$Date,d$SMA_20,col="orange3")
    legend("topleft",c(source,"SMA5","SMA20"),col=c("black","steelblue","orange3"),lty=1,bty="n")
    plot(d$Date,d$MACD,type="l",ylab="MACD",xlab="",main="MACD and signal")
    lines(d$Date,d$Signal,col="orange3"); abline(h=0,lty=3)
    plot(d$Date,d$RSI_14,type="l",ylim=c(0,100),main="RSI",ylab="RSI",xlab="Date")
    abline(h=c(30,70),lty=2,col="grey50")
  }
  print(table(combined$Symbol, combined$Rule))
  invisible(results)
}
