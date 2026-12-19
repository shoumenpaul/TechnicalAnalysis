# BDA400 A02 | Shoumen Paul | Phase 8
# From TechnicalAnalysis.Rproj, source this file. Then run:
# p8 <- prepare_display()   # or prepare_display(stock_import, phase7)
# display_stock(p8); display_statistics(p8); draw_chart(p8, "AAPL")
# files8 <- export_phase8(p8)
# A clean session downloads the 2025 portfolio through the Phase 7 loader.
# No packages beyond those used for Phase 7 are required.

prepare_display <- function(imported = NULL, results = NULL) {
  path <- "Assignment_02/01_load_and_statistics.R"
  if (!file.exists(path)) stop("Open TechnicalAnalysis.Rproj and check the script path.")
  source(path, local = TRUE)
  if (!exists("run_phase7", mode="function", inherits=FALSE))
    stop("Use the Phase 7 version of 01_load_and_statistics.R.")
  if (is.null(imported)) imported <- load_stock_data()
  if (length(imported$failures)) {
    print(imported$failures)
    stop("Resolve download errors before plotting.")
  }
  syms <- c("AAPL","MSFT","GOOGL","AMZN","NVDA")
  stopifnot(setequal(read_portfolio(), syms), length(imported$data)==5L,
            all(validate_2025(imported)$Passed))
  # Recompute from the supplied data to guard against stale workspace objects.
  fresh <- run_phase7(imported, window=20L)
  if (!is.null(results) && !isTRUE(all.equal(results, fresh)))
    stop("Phase 7 differs from this import. Check the inputs and rerun Phase 7.")
  raw <- imported$data[syms]
  rows <- lapply(syms, function(s) {
    d <- fresh$stocks[[s]]$daily
    stopifnot(nrow(d)==250L, identical(which(is.na(d$SMA)),1:19),
              all(is.finite(d$SMA[20:250])))
    d$VolumeM <- raw[[s]]$Volume / 1e6
    d$Index <- 100 * d$Close / d$Close[1]
    d
  })
  names(rows) <- syms
  audit <- data.frame(Symbol=syms, Rows=sapply(rows,nrow),
    SMA_N=sapply(rows,function(d) sum(!is.na(d$SMA))),
    Base=sapply(rows,function(d) d$Index[1]),
    LastIndex=sapply(rows,function(d) tail(d$Index,1)), row.names=NULL)
  stopifnot(sum(audit$Rows)==1250, sum(audit$SMA_N)==1155, all(audit$Base==100))
  list(raw=raw, daily=rows, stats=fresh$summary, audit=audit)
}

# Return all original columns. Use full=TRUE to print every observation.
display_stock <- function(p, symbols=names(p$raw), n=2L, full=FALSE) {
  stopifnot(length(symbols)>0, all(symbols %in% names(p$raw)), n>=1, n==floor(n))
  for (s in symbols) {
    d <- p$raw[[s]]
    cat(sprintf("\n%s   |   %d trading days   |   %s to %s\n",s,nrow(d),
                as.character(min(d$Date)),as.character(max(d$Date))))
    selected <- if (full || 2*n>=nrow(d)) d else rbind(head(d,n),tail(d,n))
    print(selected, row.names=FALSE, digits=9)
  }
  invisible(p$raw[symbols])
}

display_statistics <- function(p) {
  x <- p$stats
  x$Range <- x$Max-x$Min
  for (key in c("Mean","Median","SD","Min","Max","Range","LastSMA"))
    x[[key]] <- sprintf("%.2f",x[[key]])
  cat("\nDaily closing prices in USD | 2025 | LastSMA uses 20 trading days\n")
  print(x[c("Symbol","N","Mean","Median","SD","Min","Max","Range","LastSMA")],
        row.names=FALSE)
  print(x[c("Symbol","Mode","Frequency")],row.names=FALSE)
  invisible(x)
}

# Base R graphics use calendar dates on the x-axis. Volume has its own scale.
chart_ids <- function(p) c(names(p$daily),"Indexed","Distribution","Dispersion")
draw_chart <- function(p, id="AAPL") {
  stopifnot(length(id)==1, id %in% chart_ids(p))
  old <- par(no.readonly=TRUE)
  on.exit({layout(1); par(old)}, add=TRUE)
  ink <- "#142F46"
  blue <- "#1264A3"
  amber <- "#C54B10"
  teal <- "#007B72"
  pal <- c(blue,amber,teal,"#7946A3","#965117")
  syms <- names(p$daily)
  single <- id %in% syms
  if (single) layout(matrix(1:2,2,1), heights=c(3,1.35))
  par(family="sans", bg="white", fg=ink, col.axis=ink, las=1,
      oma=c(2.2,0,4.6,0.5), mar=c(3,5,1,1.5), mgp=c(2.7,0.65,0),
      tcl=0, cex=1, cex.axis=0.88)
  dates <- as.numeric(p$daily[[1]]$Date)
  ticks <- seq(as.Date("2025-01-01"),as.Date("2025-12-01"),by="month")
  panel <- function(xlim,ylim,time=TRUE,months=TRUE) {
    plot.new()
    plot.window(xlim,ylim,xaxs="i",yaxs="i")
    yt <- axTicks(2)
    abline(h=yt,col="#E2E9EF")
    axis(2,at=yt,lwd=0)
    if (time && months) axis(1,at=as.numeric(ticks),labels=month.abb,lwd=0)
  }
  header <- function(title, subtitle) {
    mtext(title,side=3,line=2.35,outer=TRUE,adj=.045,font=2,cex=1.42,col=ink)
    mtext(subtitle,side=3,line=.65,outer=TRUE,adj=.045,cex=.93,col="#425E72")
    mtext("Yahoo Finance via quantmod    /    2025    /    Shoumen Paul    /    BDA400 A02",
          side=1,line=.45,outer=TRUE,adj=.045,cex=.76,col="#526A7B")
  }
  if (single || id=="Indexed") xr <- range(dates)+c(-2,2)
  if (single) {
    d <- p$daily[[id]]
    par(mar=c(.6,5,1.6,1.5))
    panel(xr,extendrange(d$Close,f=.07),months=FALSE)
    lines(dates,d$Close,col=blue,lwd=1.6)
    lines(dates,d$SMA,col=amber,lwd=2.4,lty=2)
    legend("topleft",inset=c(0,-.14),xpd=NA,horiz=TRUE,bty="n",cex=.85,
           legend=c("Close (USD)","20-day SMA (USD)"),col=c(blue,amber),lwd=2,lty=1:2)
    header(paste(id," /  Daily closing price and trading volume"),
           sprintf("31 Dec 2025    |    Close  $%.2f     |    20-day average  $%.2f",
                   tail(d$Close,1),tail(d$SMA,1)))
    par(mar=c(2.5,5,1.7,1.5))
    panel(xr,c(0,max(1,d$VolumeM)*1.05))
    segments(dates,0,dates,d$VolumeM,col=teal,lwd=1.55)
    mtext("Volume (million shares)",3,line=.35,adj=0,cex=.84,col=ink)
  } else if (id=="Indexed") {
    y <- sapply(p$daily,function(d) d$Index)
    par(mar=c(3,5,1.8,1.5))
    panel(xr,extendrange(y,f=.06))
    abline(h=100,col="#637687",lty=3)
    matlines(dates,y,type="l",col=pal,lwd=1.7,lty=c(1,2,3,4,5))
    legend("topleft",inset=c(0,-.10),xpd=NA,horiz=TRUE,bty="n",cex=.85,
           legend=syms,col=pal,lwd=2,lty=1:5)
    header("Relative closing prices  /  First trading day = 100",
           "Each line starts at 100 on 2 January. Price changes exclude dividends.")
  } else if (id=="Distribution") {
    x <- lapply(p$daily,function(d) d$Close)
    panel(c(.5,5.5),extendrange(unlist(x),f=.06),FALSE)
    boxplot(x,add=TRUE,axes=FALSE,col="#C8E4EE",border=ink,medcol=amber,
            medlwd=3,outpch=1,outcol=blue,boxwex=.55)
    axis(1,at=1:5,labels=syms,lwd=0)
    header("Daily closing price distributions  /  USD",
           "Boxes show the middle 50% of closes. Orange lines mark medians.")
  } else {
    z <- p$stats[order(-p$stats$SD),]
    panel(c(.5,5.5),c(0,max(z$SD)*1.22),FALSE)
    rect(1:5-.29,0,1:5+.29,z$SD,col=teal,border=NA)
    text(1:5,z$SD,sprintf("$%.2f",z$SD),pos=3,font=2,col=ink)
    axis(1,at=1:5,labels=z$Symbol,lwd=0)
    header("Spread of daily closing prices  /  USD",
           "Sample standard deviation of price levels over 250 trading days per stock.")
  }
  invisible(id)
}

# Close each device even if a plotting error occurs.
write_chart_device <- function(p, ids, path, pdf_file=FALSE) {
  if (pdf_file) pdf(path,width=11,height=7,onefile=TRUE,useDingbats=FALSE) else
    png(path,width=11,height=7,units="in",res=300,bg="white")
  on.exit(dev.off())
  for (id in ids) draw_chart(p,id)
}

export_phase8 <- function(p, folder="Assignment_02/phase8_outputs", overwrite=FALSE) {
  ids <- chart_ids(p)
  names8 <- c(paste0(ids,".png"),"Charts_2025.pdf","Statistics_2025.csv")
  paths <- file.path(folder,names8)
  if (!overwrite && any(file.exists(paths)))
    stop("Outputs exist. Choose a new folder or set overwrite=TRUE to replace these files.")
  dir.create(folder,recursive=TRUE,showWarnings=FALSE)
  stopifnot(dir.exists(folder))
  for (i in seq_along(ids)) write_chart_device(p,ids[i],paths[i])
  write_chart_device(p,ids,paths[9],TRUE)
  write.csv(p$stats,paths[10],row.names=FALSE)
  check_png <- function(path) {
    b <- readBin(path,"raw",n=24)
    length(b)==24 && identical(as.integer(b[1:8]),c(137L,80L,78L,71L,13L,10L,26L,10L)) &&
      all(readBin(b[17:24],"integer",n=2,endian="big")==c(3300,2100))
  }
  ok <- c(vapply(paths[1:8],check_png,logical(1)),
          identical(readBin(paths[9],"raw",4),charToRaw("%PDF")),
          isTRUE(all.equal(read.csv(paths[10],colClasses=c(Mode="character")),
                           p$stats,check.attributes=FALSE)))
  out <- data.frame(File=names8,Bytes=file.size(paths),Verified=unname(ok))
  print(out,row.names=FALSE)
  stopifnot(all(out$Bytes>0),all(out$Verified))
  invisible(out)
}
