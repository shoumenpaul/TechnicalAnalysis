# Technical Analysis Using R — Preliminary Stage

Shoumen Paul · CDI College · Data Analytics with Capstone · BDA400 · Assignment 2 (5%)

[Repository home](https://github.com/shoumenpaul/TechnicalAnalysis) · [Portfolio](portfolio.txt) · [Import and statistics](01_load_and_statistics.R) · [Display and charts](02_display_and_visualization.R) · [Eight-page PDF](phase8_outputs/Charts_2025.pdf) · [Statistics CSV](phase8_outputs/Statistics_2025.csv)

## 01   Setup and project structure

The TechnicalAnalysis repository contains the RStudio project at its root. Assignment_02 holds the ticker list, two R scripts, this assignment README and the phase8_outputs directory. The scripts resolve paths from the project root.

### 1. Create and clone the repository

Sign into GitHub, create TechnicalAnalysis and initialize its README. Create Assignment_02/README.md and commit it. In Git Bash, run git --version, then git clone https://github.com/shoumenpaul/TechnicalAnalysis.git. Enter the cloned folder with cd TechnicalAnalysis and run git status. Authenticate with an account that has repository access.

### 2. Configure Windows 11

Install R for Windows from CRAN first. Review the destination, components, startup settings, shortcuts and installation progress. Finish setup and launch R. Install RStudio Desktop from Posit, open it and verify R with sessionInfo(). Choose File → New Project → Existing Directory and select the cloned TechnicalAnalysis folder. For subsequent sessions, open TechnicalAnalysis.Rproj.

### 3. Check the packages

Run the following in the R console. The installation command runs only for missing packages. quantmod retrieves prices and zoo supplies the date index. TTR, xts and ggplot2 were included in the setup. The charts use base R graphics and the moving average uses stats::filter.

```r
pkgs <- c("quantmod", "TTR", "xts", "zoo", "ggplot2")
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing)) install.packages(missing)
sapply(pkgs, function(x) as.character(packageVersion(x)))
sessionInfo()
```

### 4. Prepare the portfolio

Save a plain text file named portfolio.txt inside Assignment_02. Use one uppercase symbol per line in the following order.

```text
AAPL
MSFT
GOOGL
AMZN
NVDA
```

## 02   Import and reproduce the analysis

Restart R in TechnicalAnalysis.Rproj and run these blocks from the root. Internet access is required for Yahoo Finance. The calendar, symbol checks and chart annotations are specific to this five-stock 2025 study.

```r
source("Assignment_02/01_load_and_statistics.R")
stock_import <- load_stock_data()
print(stock_import$failures)
print(validate_2025(stock_import))
phase7 <- run_phase7(stock_import, window = 20L)
show_phase7(phase7)
source("Assignment_02/02_display_and_visualization.R")
p8 <- prepare_display(stock_import, phase7)
display_stock(p8, n = 2L)
display_statistics(p8)
print(p8$audit)
draw_chart(p8, "Indexed")
```

### Import and validation

read_portfolio() trims whitespace, removes blanks, converts symbols to uppercase and retains one copy of each ticker. fetch_yahoo() calls quantmod::getSymbols() one symbol at a time. The request extends one day beyond 31 December to include the final trading session. load_stock_data() filters to the requested dates and stores separate data frames in stock_import$data. Each contains Date, Open, High, Low, Close, Volume and Adjusted.

### Checks before calculation

validate_2025() compares each ordered date sequence with sessions_2025(), which excludes weekends and full market closures, including 9 January. It checks for missing cells, positive finite prices, nonnegative volume and valid high/low bounds. All five stocks passed with 250 rows each. If downloads fail, inspect the messages and retry the failed symbols with stock_import <- load_stock_data(previous = stock_import). Repeat validation before continuing.

### Display and export

display_stock() prints the first and last rows for each symbol. Use View(p8$raw$AAPL) for the entire Apple table. prepare_display() checks the supplied Phase 7 results against a fresh calculation. Export to a new temporary directory to protect existing files. For a first export into an empty project output folder, use export_phase8(p8).

```r
ids <- chart_ids(p8)
files8 <- export_phase8(p8, folder = tempfile("charts-"))
stopifnot(length(ids) == 8L, nrow(files8) == 10L, all(files8$Verified))
```

## 03   Closing prices and moving averages

Each observation is a daily Close in US dollars rounded to the quoted cent. The analysis excludes dividends. Statistics retain their calculated precision in the CSV. The table shows three decimal places for medians to preserve half-cent values.

| Stock | Mean | Median | SD | Min | Max | SMA 20 |
| --- | --- | --- | --- | --- | --- | --- |
| AAPL | 232.24 | 230.005 | 26.47 | 172.42 | 286.19 | 275.47 |
| MSFT | 464.43 | 479.690 | 50.52 | 354.56 | 542.07 | 483.41 |
| GOOGL | 210.89 | 192.375 | 51.30 | 144.70 | 323.44 | 312.23 |
| AMZN | 217.67 | 222.120 | 17.10 | 167.32 | 254.00 | 228.77 |
| NVDA | 153.90 | 158.790 | 29.77 | 94.31 | 207.04 | 182.50 |

### Mean and median

The mean divides the sum of closes by 250. The median averages sorted positions 125 and 126. GOOGL averaged $210.89 against a median of $192.375. Its high prices late in the year raised the mean above the middle of the distribution. MSFT had the highest mean and median per share.

### Mode and frequency

calculate_statistics() counts closing prices at cent precision and keeps all ties. AAPL had four modes ($201.00, $237.88, $254.43 and $278.78). AMZN had five ($205.71, $222.54, $222.69, $232.38 and $235.42). NVDA also had five ($133.57, $140.11, $170.78, $177.82 and $183.16). Each occurred twice in 250 sessions. Every MSFT and GOOGL close occurred once, so the output reads “No repeat.” The repeated prices describe very few days.

### Dispersion

Sample SD is the square root of the sum of squared deviations from the mean divided by 249. The range uses only the two extremes. MSFT had the widest range ($187.51), while GOOGL had the largest SD ($51.30). A sustained change in price level can increase SD even when daily moves are small.

### Trailing average and verification

Each 20-session simple moving average (SMA) gives the current close and previous 19 closes equal weight. The first 19 rows have no complete window. Each stock yields 231 averages, or 1,155 overall. For AAPL the first 20 closes totalled $4,691.74, giving $234.587 on 31 January. The final window totalled $5,509.45, giving $275.4725. verify_statistics() independently checks cent-based sums, sorted medians, frequencies, sample SD, bounds and every rolling window.

## Chart gallery

The solid blue line tracks the close. The dashed orange line follows the 20-session average. Teal bars show volume in millions of shares. Each chart uses its own vertical scales.

### Apple

![Apple in 2025](phase8_outputs/AAPL.png)

Apple fell to a closing low of $172.42 in April as trading volume rose sharply. The recovery accelerated in August and reached $286.19 in December. The final close of $271.86 was $3.61 below the trailing average.

### Microsoft

![Microsoft in 2025](phase8_outputs/MSFT.png)

Microsoft recovered from $354.56 in April and reached $542.07 later in the year. Its late-year pullback brought the final close of $483.62 within $0.21 of the 20-session average.

### Alphabet

![Alphabet in 2025](phase8_outputs/GOOGL.png)

Alphabet gained ground after its April low of $144.70. The September rise and renewed gains in November lifted the close to $313.00 by year-end, $0.77 above its SMA. The high was $323.44.

### Amazon

![Amazon in 2025](phase8_outputs/AMZN.png)

Amazon reached a low of $167.32 in April. A high-volume jump near the end of October preceded a peak of $254.00. The final close of $230.82 was $2.05 above its SMA.

### NVIDIA

![NVIDIA in 2025](phase8_outputs/NVDA.png)

NVIDIA moved from $94.31 in April to a peak of $207.04 in the autumn. It ended at $186.50, about $4 above the trailing mean. The largest volume spike occurred in January, well before the spring low.

### Relative price changes

![Relative price changes in 2025](phase8_outputs/Indexed.png)

For each date, divide the close by the 2 January close and multiply by 100. Subtracting 100 gives the percentage price change. Through 31 December, GOOGL gained 65.23%, NVDA 34.84%, MSFT 15.54%, AAPL 11.49% and AMZN 4.81%. These changes exclude dividends and begin at the first observed close.

### Distribution of daily closes

![Distribution of daily closes in 2025](phase8_outputs/Distribution.png)

The orange lines show medians and the boxes span the central half of prices. MSFT had the highest median. AMZN had a narrow box with several unusually low observations below the lower whisker. These points merit review and were retained. The boxplot removes the time sequence, so use the price charts to locate those days.

### Spread of closing prices

![Spread of closing prices in 2025](phase8_outputs/Dispersion.png)

GOOGL ($51.30) and MSFT ($50.52) had similar dollar dispersion despite very different average prices. NVDA ($29.77), AAPL ($26.47) and AMZN ($17.10) followed. Comparing daily percentage returns would answer a different question about day-to-day volatility.

### Reading the charts

The solid blue line tracks daily closes. The dashed orange average reacts gradually because each new close replaces only one of 20 observations. Teal bars show daily volume in millions of shares. Compare values against their axes because each stock uses its own price and volume scales. A volume spike alone cannot establish what caused a price change.

### Interpretation limits

The five tickers are a selected group. The results describe individual price histories. No portfolio weights, reinvested dividends or transaction costs are included. No combined portfolio return was calculated. Yahoo Finance may revise historical data. Compare a fresh run with the committed CSV before drawing conclusions about differences.

### Export and version control

The export checks eight 3300 × 2100 PNG headers, the PDF signature, nonzero file sizes and the reimported CSV. The PDF contains five price and volume charts followed by the indexed comparison, boxplots and SD ranking. The R console confirmed agreement between the CSV and p8$stats. Git revision 6c6a287 recorded the visualization work and 1ea141b updated the PDF. Local main and origin/main matched after the push.

## Sources and software

CDI College. BDA400 Assignment 2, Technical Analysis using R, Preliminary Stage. Course handout, pp. 1–6.

[Yahoo Finance • historical daily prices and volume](https://finance.yahoo.com/)

[R Project • R for Windows](https://cran.r-project.org/bin/windows/base/)

[Posit • RStudio Desktop](https://posit.co/download/rstudio-desktop/)

[CRAN • quantmod](https://cran.r-project.org/package=quantmod)

[GitHub • Git setup](https://docs.github.com/en/get-started/git-basics/set-up-git)
