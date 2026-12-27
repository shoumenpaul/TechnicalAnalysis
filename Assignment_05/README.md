# BDA400 Assignment 5 — Technical Analysis using R, Development Phase

**Student:** Shoumen Paul | **Institution:** CDI College | **Program:** Data Analytics with Capstone  
**Course:** BDA400 – Data Science Tools and Techniques | **Date:** December 27, 2026  
**Existing repository:** https://github.com/shoumenpaul/TechnicalAnalysis  
**Target folder:** Assignment_05 (create/push yourself; verify link in GitHub before submitting)

## Quick start — Windows 11 / RStudio
1. Download and unzip the package. Copy the entire Assignment_05 directory into your existing TechnicalAnalysis Git repository beside Assignment_02.
2. Open TechnicalAnalysis.Rproj. In the R console, from the project root, run:
   ```r
   source("Assignment_05/import_assignment02.R")
   ```
   This reuses the Assignment 2 Yahoo Finance importer. If it fails, resolve the download or export original A02 data for each symbol from stock_import$data. Do not substitute demo stock labels for actual prices. CSV columns must be Date, Open, High, Low, Close, Volume.
3. Change to Assignment_05 in RStudio (Session > Set Working Directory > Choose Directory) or execute `setwd("Assignment_05")` once from the project root.
4. Run the verification first:
   ```r
   source("tests/test_indicators.R")
   ```
   Inspect every line. Expected: 42 PASS, but this is a target, not a recorded result. A failure must be resolved before submission.
5. Run the real portfolio:
   ```r
   source("run_analysis.R")
   real_results <- run_analysis()
   View(real_results$AAPL)
   ```
   Example date/timeframe/source filter:
   ```r
   weekly <- run_analysis(start="2025-01-01", end="2025-12-31",
                         timeframe="weekly", source="Close")
   ```
   Offline demonstration only: `demo <- run_analysis(demo=TRUE)`. The two generated demo series are synthetic, not historic quotes.
6. Open verification/PaulShoumen_BDA400_A05_Verification.xlsx in Excel or import into Google Sheets. The 13 independent spreadsheet spot checks matched Python reference values when prepared. Verify them yourself and capture your own screenshots.
7. Complete the personal verification notes, AI declaration, and screenshot checklist. Push Assignment_05 through Git and confirm the exact folder URL and instructor access.

## Files
- sma.R, ema.R, macd.R, stdev.R, linreg.R, rsi.R, stoch_rsi.R, crossover.R, crossunder.R — nine instructor-required function scripts.
- load_indicators.R — loads the nine files in dependency order.
- import_assignment02.R — reuses the Assignment 2 data import. Only the external data retrieval depends on Assignment 2's quantmod; all nine new indicators use core R.
- analysis_pipeline.R and run_analysis.R — read, validate, filter daily/weekly and source, align indicators, produce educational signals and CSV / PDF chart outputs.
- data/portfolio.txt — AAPL, MSFT, GOOGL, AMZN, NVDA.
- data/demo/ — clearly synthetic offline OHLCV fixture; 110 weekdays per symbol, not an exchange calendar.
- tests/test_indicators.R — 42 executable tests.
- verification/ — Python-generated expected values, formula-based spreadsheet, static signature audit, and manual verification guidance.
- outputs/ — results created by your actual RStudio run.
- evidence/ — save authentic screenshots here after your own runs.
- PaulShoumen_BDA400_A05.pdf — implementation report and cover.
- AI_Assistance_and_Reflection.md — transparent AI record and student completion fields.
- SUBMISSION_CHECKLIST.md — final checks.

## Interface choices based on assignment pages 2–19
SMA: compact n-period+1 output, trailing window. EMA: first price seed, all n values. MACD: named list with macd_line, signal_line, histogram. stdev: population SD (divide by n). linreg: inclusive exact subset from instructor pseudocode; reject subsets under two observations. RSI: follows the page 14 loop literally (seed with first p changes, then update at index p+1 with the p-th change again); this differs from conventional Wilder initialization. Flat RSI is defined as 50; gain-only 100; loss-only 0; insufficient history produces NAs. StochRSI: global finite RSI extrema, then compact SMA of normalized values for K and K for D; leading NA propagates, zero range undefined. This differs from rolling-window StochRSI and has look-ahead, so it is NOT used for trading signals. Crossover returns "None", "Up", "Down"; crossunder returns "None" on first row and "True"/"False" after, following pseudocode instead of inconsistent Boolean description. A missing pair is not a crossing. The pipeline independently marks warm-up in its Rule.

## Data source and limitations
Assignment 2 report records Yahoo Finance via quantmod, Jan 2–Dec 31 2025, 250 daily sessions per ticker, 1,250 records in total. Raw daily CSV exports are not in this package; regenerate locally or use your original saved A02 exports. Market results are unverified until imported and executed. Do not claim live results or backtest returns from the synthetic fixture. No strategy profitability is claimed. Signals are algorithmic exercise labels only; they are not investment recommendations.

## Sources
- CDI College, BDA400 Assignment 5: Technical Analysis using R, Development Phase (pp. 1–23), provided course document.
- Shoumen Paul, BDA400 Assignment 2: Technical Analysis using R, Preliminary Stage (pp. 1, 3–5), supplied prior report.
- Yahoo Finance data via Assignment 2's quantmod retrieval; source site: https://finance.yahoo.com/
