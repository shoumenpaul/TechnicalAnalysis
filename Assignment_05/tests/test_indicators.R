# Run in Assignment_05: source("tests/test_indicators.R")
source("load_indicators.R")
load_indicators()
source("analysis_pipeline.R")
expected <- read.csv("verification/Expected_Indicator_Values.csv",na.strings=c("","NA"),
                     colClasses=c(rep("numeric",13),"character","character"))
scalar <- read.csv("verification/Expected_Scalar_Values.csv",stringsAsFactors=FALSE)
get_scalar <- function(metric) scalar$Expected[match(metric,scalar$Metric)]
x <- expected$Price; y <- expected$Comparison; n <- length(x)
results <- data.frame(Test_ID=character(),Function=character(),Description=character(),
                      Status=character(),Detail=character())
same <- function(actual,wanted) {
  if (!isTRUE(all.equal(actual,wanted,tolerance=1e-9,check.attributes=FALSE)))
    stop(paste("Mismatch:",paste(all.equal(actual,wanted,tolerance=1e-9,check.attributes=FALSE),collapse="; ")))
  TRUE
}
expect_error <- function(expr) {
  err <- tryCatch({force(expr);NULL},error=function(e)e)
  if (!inherits(err,"error")) stop("Expected an error")
  TRUE
}
test <- function(id,fun,description,expression) {
  detail <- tryCatch({if(!isTRUE(force(expression))) stop("Expectation not TRUE"); "Matched expected"},
                     error=function(e)conditionMessage(e))
  results[nrow(results)+1L,] <<- list(id,fun,description,
                                    if(detail=="Matched expected")"PASS" else "FAIL",detail)
}
test("TC01","sma","15 sample prices; all 13 SMA values",same(sma(x,3),expected$SMA3[3:n]))
test("TC02","ema","15 sample prices; independently weighted EMA",same(ema(x,3),expected$EMA3))
test("TC03","macd","MACD line",same(macd(x,3,5,2)$macd_line,expected$MACD))
test("TC04","macd","Signal line",same(macd(x,3,5,2)$signal_line,expected$Signal))
test("TC05","macd","Histogram",same(macd(x,3,5,2)$histogram,expected$Histogram))
test("TC06","stdev","Population SD; compared with Python",same(stdev(x),get_scalar("Population_SD")))
test("TC07","linreg","Instructor subset slope",same(linreg(x,7,1)$slope,get_scalar("Regression_Slope")))
test("TC08","linreg","Instructor subset intercept",same(linreg(x,7,1)$intercept,get_scalar("Regression_Intercept")))
test("TC09","linreg","Fitted vector",same(linreg(x,7,1)$predicted_values,scalar$Expected[grep("^Prediction_",scalar$Metric)]))
test("TC10","rsi","15 values with warm-up",same(rsi(x,5),expected$RSI5))
test("TC11","stoch_rsi","K3 compact output",same(stoch_rsi(x,5,3,3)$k_line,expected$K3[3:n]))
test("TC12","stoch_rsi","D3 compact output",same(stoch_rsi(x,5,3,3)$d_line,expected$D3[5:n]))
test("TC13","crossover","Both directions and equality",same(crossover(x,y),expected$Crossover))
test("TC14","crossunder","Only downward crossings",same(crossunder(x,y),expected$Crossunder))
test("TC15","sma","Period one",same(sma(x,1),x))
test("TC16","sma","Period exceeds data",expect_error(sma(x,n+1)))
test("TC17","sma","Missing window propagates",same(sma(c(1,NA,3),2),c(NA_real_,NA_real_)))
test("TC18","ema","Single observation",same(ema(42,3),42))
test("TC19","ema","Invalid period",expect_error(ema(x,0)))
test("TC20","macd","Constant source",same(macd(rep(10,5),3,5,2)$histogram,rep(0,5)))
test("TC21","macd","Invalid period order",expect_error(macd(x,5,3,2)))
test("TC22","stdev","Population 1,2,3,4",same(stdev(1:4),sqrt(1.25)))
test("TC23","stdev","Constant source",same(stdev(rep(3,4)),0))
test("TC24","linreg","Exact straight line",same(linreg(2*(1:8)+1,4,0)$slope,2))
test("TC25","linreg","Offset outside length",expect_error(linreg(x,5,5)))
test("TC26","linreg","Nonestimable subset",expect_error(linreg(x,5,4)))
test("TC27","rsi","All increases",same(tail(rsi(1:9,3),6),rep(100,6)))
test("TC28","rsi","All decreases",same(tail(rsi(9:1,3),6),rep(0,6)))
test("TC29","rsi","Flat series",same(tail(rsi(rep(5,9),3),6),rep(50,6)))
test("TC30","rsi","Insufficient history",same(rsi(1:4,5),rep(NA_real_,4)))
test("TC31","stoch_rsi","Flat RSI gives undefined normalization",all(is.na(stoch_rsi(rep(7,20),5,3,3)$d_line)))
test("TC32","stoch_rsi","Short input (brief's example)",all(is.na(stoch_rsi(x[1:10],14,3,3)$d_line)))
test("TC33","crossover","Length mismatch",expect_error(crossover(1:3,1:2)))
test("TC34","crossunder","Length mismatch",expect_error(crossunder(1:3,1:2)))
test("TC35","crossover","First row only",same(crossover(2,1),"None"))
test("TC36","crossunder","First row only",same(crossunder(1,2),"None"))
test("TC37","crossover","Missing pair is not a crossing",same(crossover(c(NA,2,1),c(1,1,1)),rep("None",3)))
test("TC38","pipeline","Fixture daily rows and aligned outputs",{
  raw <- read_ohlcv("data/demo/DEMO_A.csv")
  z <- compute_indicators(filter_market(raw,"2025-01-01","2025-12-31"))
  nrow(z)==110L && length(z$SMA_20)==110L && sum(is.na(z$SMA_20))==19L
})
test("TC39","pipeline","Weekly aggregation preserves volume",{
  raw <- read_ohlcv("data/demo/DEMO_A.csv")
  w <- filter_market(raw,"2025-01-01","2025-12-31","weekly")
  same(sum(w$Volume),sum(raw$Volume)) && nrow(w)<nrow(raw)
})
test("TC40","pipeline","Source and date filter",{
  raw <- read_ohlcv("data/demo/DEMO_A.csv")
  z <- filter_market(raw,"2025-01-06","2025-01-10","daily","Open")
  nrow(z)==5L && same(z$Source,z$Open)
})
test("TC41","pipeline","RSI and Stoch bounds",{
  raw <- read_ohlcv("data/demo/DEMO_A.csv")
  z <- compute_indicators(filter_market(raw,"2025-01-01","2025-12-31"))
  all(z$RSI_14>=0 & z$RSI_14<=100,na.rm=TRUE) &&
    all(z$Stoch_K>=0 & z$Stoch_K<=1,na.rm=TRUE)
})
test("TC42","pipeline","No trading signal before both averages exist",{
  raw <- read_ohlcv("data/demo/DEMO_A.csv")
  z <- compute_indicators(filter_market(raw,"2025-01-01","2025-12-31"))
  all(z$Rule[1:20]=="Warm-up")
})
dir.create("outputs",showWarnings=FALSE)
write.csv(results,"outputs/R_Test_Results.csv",row.names=FALSE)
print(results,row.names=FALSE)
cat("\n",sum(results$Status=="PASS"),"PASS /",nrow(results),"tests\n")
if (any(results$Status=="FAIL")) stop("One or more tests failed; inspect R_Test_Results.csv")
