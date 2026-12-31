# BDA400 Assignment 6 — Final Project Report

**Technical Analysis using R, Visualization Phase**

| Field | Details |
|---|---|
| Student | Shoumen Paul |
| Institution | CDI College |
| Program | Data Analytics with Capstone |
| Course | BDA400 — Data Science Tools and Techniques |
| Assignment | 6 (15% of course grade) |
| Prepared | December 30, 2026 |
| Status | Initial repository upload and public access verified; final document update prepared |

## 1. Project overview

The third stage of the technical analysis project extends the earlier stock-data and indicator development work into an interactive R Shiny dashboard. The dashboard retrieves historical stock observations, visualizes prices, displays technical indicators, identifies moving-average crossover events and exports the displayed dataset. Its purpose is educational analysis, not investment advice or automated trading.

## 2. Implementation and reproduction

The saved `app.R` is organized into seven commented sections: packages and indicator functions, data acquisition and aggregation, indicator calculation and crossover rules, graphics, user interface, reactive server/export, and launch. It sources the Assignment 5 functions from `indicators/` using relative paths. The saved code was inspected for this report; the student's final local copy has not been independently compared byte for byte.

From the Assignment_06 working directory, run the following in RStudio. Install missing packages only:

```r
required <- c("shiny", "ggplot2", "quantmod", "plotly", "xts", "zoo")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) install.packages(missing)
shiny::runApp("app.R")
```

The sourced files must be present: `indicators/sma.R`, `ema.R`, `rsi.R`, `macd.R`, `crossover.R` and `crossunder.R` (all in the indicators directory). Retain any additional files required by the actual local project. Yahoo Finance retrieval requires internet access. Alternatively, select **Local historical CSV**, choose an OHLCV CSV for the matching stock, set the dates and click **Load data**. Required columns are Date (YYYY-MM-DD), Open, High, Low, Close and Volume; the validated export contains these columns. A local reload has different source provenance and must not overwrite the verified Yahoo baseline.

To reproduce the baseline, select AAPL, Yahoo Finance, January 1–December 31, 2025, Daily, and the indicator settings below. Enable the desired overlays; choose Line, Candlestick or Area. Click Load data when source, ticker or date settings change. Scroll to the recent-values section and use Export CSV to download all observations. Preserve the validated baseline file separately from exploratory exports.

To verify saved evidence without fetching new market data, stop the app and run:

```r
source("tests/test_trading_signals.R")
source("tests/05_Final_Project_Verification.R")
```

The second script is the Phase 5 project audit. The audit output is present in the repository file inventory; its actual results should be checked in `documentation/Phase5_Verification_Summary.csv`. The Phase 4 script verifies the fixed baseline, not every possible dashboard input.

## 3. Data collection and visualization

The saved dashboard uses quantmod for Yahoo Finance retrieval and supports a local historical CSV. OHLCV data (open, high, low, close and volume) are checked for required fields, complete numeric observations, duplicate dates and plausible prices/volume. Rows are sorted by date. Weekly and monthly bars use the first open, maximum high, minimum low, last close and summed volume. Invalid dates, unavailable data and invalid period combinations are handled by validation messages in the saved implementation. These are code-supported features; every exception path and local data source have not been independently runtime-tested in this report.

The user interface offers five stock symbols (AAPL, AMZN, GOOGL, MSFT and NVDA), daily/weekly/monthly frequencies, three chart types, individual indicator controls and adjustable periods. ggplot2 creates the price and indicator graphics; Plotly supplies hover and zoom interaction. Moving averages and EMA appear over price, while RSI and MACD occupy aligned, independently toggleable panels with appropriate scales. This keeps the oscillator units separate from the USD price axis. The table displays the latest 15 bars; the CSV export includes all displayed bars and provenance fields.

## 4. Technical indicators and trading logic

| Indicator | Baseline | Purpose |
|---|---:|---|
| Short SMA | 20 bars | Average closing prices over the shorter window |
| Long SMA | 50 bars | Average closing prices over the longer window |
| EMA | 12 bars | Exponentially weighted price trend |
| RSI | 14 bars | Momentum oscillator, displayed on a 0–100 scale |
| MACD | 12/26/9 bars | Difference of fast and slow EMAs, signal line and histogram |

Each setting is expressed in displayed bars, not necessarily calendar days. The application aligns compact SMA results using leading missing values. Let D(t) = SMA20(t) minus SMA50(t). A Buy is a transition from nonpositive to positive D, while Sell is a transition from nonnegative to negative D; otherwise the eligible observation is Hold. A missing current or previous usable moving-average pair is a Warm-up bar. This implements the crossover event described in the assignment's prose rather than issuing a repeated signal for every bar on the same side of a moving average.

For the 20/50 baseline, the first valid long SMA is at bar 50; bar 51 is the first eligible comparison. The export includes 19 initial short-SMA missing values, 49 initial long-SMA missing values and 14 initial RSI missing values. Warm-up is not a Buy, Sell or Hold signal.

## 5. Approved baseline results

| Measure | Observed result |
|---|---|
| Stock / source | AAPL / Yahoo Finance |
| Selected dates | January 1–December 31, 2025 |
| Observed trading dates | January 2–December 31, 2025 (prior dashboard record) |
| Dataset | 250 rows × 17 columns |
| Timeframe | Daily |
| Last closing price | USD 271.86 (dashboard display) |
| Period closing-price change | +11.49% (dashboard display) |
| Independent functional tests | 7/7 passed |
| Signal agreement | 250/250 (100%) |
| Annotation scenarios | 3/3 passed |

| Signal | Count | Percentage of 250 bars |
|---|---:|---:|
| Buy | 2 | 0.8% |
| Sell | 1 | 0.4% |
| Hold | 197 | 78.8% |
| Warm-up | 50 | 20.0% |
| **Total** | **250** | **100.0%** |

The period change compares the first and last unadjusted closing prices, not actual portfolio return. Signal classification agreement is a software-verification result, not predictive accuracy.

### Independent numerical spot checks

| Date | Previous SMA difference | Current SMA difference | Verified label |
|---|---:|---:|---|
| 2025-03-17 | NA | -0.154900 | Warm-up |
| 2025-03-18 | -0.154900 | -1.120700 | Hold |
| 2025-06-06 | -0.082101 | +0.591599 | Buy |
| 2025-06-16 | +0.465800 | -0.080800 | Sell |
| 2025-07-11 | -0.241200 | +0.378800 | Buy |

Values are taken from the recorded Phase 4 Console review, rounded as reported. The student approved the numerical checks and signal totals on December 30, 2026.

## 6. Testing and troubleshooting

| Test | Description | Phase 4 result |
|---|---|---|
| TC01 | Provenance, date range and 250-row export | PASS |
| TC02 | Independent 20-period SMA comparison | PASS |
| TC03 | Independent 50-period SMA comparison | PASS |
| TC04 | Warm-up and first eligible comparison | PASS |
| TC05 | All 250 signal classifications | PASS |
| TC06 | Baseline signal count reconciliation | PASS |
| TC07 | Crossover and boundary spot checks | PASS |

Testing initially failed because an older export used 3/6 SMA and 5-period RSI settings instead of the 20/50 SMA and 14-period RSI baseline. A fresh export was checked before replacement. The original CSV was backed up; a subsequent Windows permission-denied error was resolved before functional testing resumed. The independent test script then passed all seven groups without changing the expected baseline counts. The exact cause of the temporary Windows lock was not established.

The Buy/Sell annotations appeared when enabled and disappeared when disabled; enabling both annotation controls displayed Hold markers too. This interaction was verified separately from the numerical test.

## 7. Rubric traceability and evidence

| Official criterion | Marks available | Evidence / verification |
|---|---:|---|
| Choose data source | 5 | Yahoo baseline; local CSV option in saved code |
| Install/load packages | 5 | Package checks in app.R; local package evidence to inspect |
| Fetch historical data | 10 | 250 AAPL records, Phase 4 TC01 |
| Shiny app skeleton | 5 | UI, server and launch in app.R |
| Interactive widgets | 10 | Phase 3 controls and dashboard screenshots |
| Visualize stock data | 15 | Line/candlestick/area implementations; Phase 3 evidence |
| Add indicator layers | 15 | SMA/EMA price overlays; RSI/MACD aligned panels |
| Toggle indicators | 10 | Phase 3 indicator toggling evidence |
| Define trading rules | 5 | Section 4; commented app.R |
| Implement correctly | 10 | TC02–TC07 and spot checks |
| Annotate chart | 10 | Phase 4 S09–S11 |
| **Total** | **100** | Evidence map, not an awarded mark |

The highest rubric band mentions multiple data sources and exception handling. The saved code supports Yahoo and local CSV with validation. Only the approved Yahoo baseline is independently documented here; do not claim that a second independent live source or every exception was tested.

### Evidence index

| Evidence location (relative to Assignment_06) | Purpose / status |
|---|---|
| data/AAPL_daily_indicators.csv | Corrected baseline; approved |
| tests/test_trading_signals.R | Independent Phase 4 test |
| tests/Phase4_Signal_Counts.csv | Counts; student confirmed inspection |
| tests/Phase4_Signal_Spot_Checks.csv | Spot checks; student confirmed inspection |
| Screenshots/P04_S05_* | Corrected CSV validation |
| Screenshots/P04_S07_* | 7/7 test output |
| Screenshots/P04_S08_* | Evidence CSV inspection; student-confirmed |
| Screenshots/P04_S09_* | Buy/Sell markers enabled |
| Screenshots/P04_S10_* | Markers disabled |
| Screenshots/P04_S11_* | Corrected Hold test; both controls enabled |
| Screenshots/P03_S08_*; P03_S09_* | Monthly timeframe and indicator toggling |
| tests/05_Final_Project_Verification.R | Phase 5 audit script |
| documentation/Phase5_Verification_Summary.csv | Phase 5 audit output; actual results not supplied for independent review |
| Screenshots/P05_S01_* through P05_S04_* | Inventory, script, results and audit CSV screenshots staged |
| Screenshots/P05_S06_* and P05_S07_* | Report and AI declaration screenshots staged |
| P05_S11_GitHub_Repository and P05_S12_Public_Access_Verification | Signed-in and signed-out GitHub folder screenshots reviewed in conversation; student to retain locally |

Screenshot prefixes permit the original PNG/WebP extensions. Keep only authentic evidence and the corrected S11 image. Earlier failed attempts may be retained locally for troubleshooting history. Before public upload, inspect screenshots for personal file paths, credentials or unrelated private information, and confirm rights to redistribute any historical dataset.

## 8. Limitations and conclusion

Signals rely on historical closing prices, selected timeframes and indicator periods. Crossovers lag the market and can be false or frequent, particularly during sideways prices. Transaction costs, dividends, slippage, position sizing and actual returns are not modeled. Source availability and upstream data revisions can affect future runs; the validated baseline supports reproducible verification. Short date ranges or coarse timeframes may not contain enough bars to calculate indicators.

The project successfully integrates historical visualization, adjustable indicators and reproducible crossover classification for the approved AAPL baseline. No further change to the verified calculation logic is indicated. The student confirmed Phase 4 completion; Phase 5 project inventory and documentation still require final review, including dependencies and clean-session application launch if not already evidenced.

## 9. Submission readiness

The course brief requires all R code in a repository, a cover page containing student name, title, project description and repository link, and the cover page on the LMS. The assignment link is:

https://github.com/shoumenpaul/TechnicalAnalysis/tree/main/Assignment_06

### Verified GitHub integration

| Checkpoint | Result |
|---|---|
| Repository | shoumenpaul/TechnicalAnalysis |
| Branch | main |
| Initial assignment commit | `4fbf975` |
| Commit message | Complete BDA400 Assignment 6 - R Shiny technical analysis dashboard |
| Initial staging summary | 56 files changed; 1,890 insertions |
| Direct assignment URL | Available in signed-in browser |
| Public access | Verified using the student's signed-out Chrome Incognito screenshot |
| LMS submission | Pending student upload |

The earlier 404 is resolved. The GitHub folder and README rendered without requiring authentication; the screenshot shows the public Sign in / Sign up controls and the same assignment commit. This verifies public visibility of the assignment folder, not an instructor's actual review or execution of every file. The final revised report and cover page still need to replace their earlier copies in the local repository and be committed and pushed. The initial commit identifier above is a historical reference, not a prediction of the final documentation commit.

Retain `app.R`, all required indicator files, the README, approved evidence and documentation in Assignment_06. Ensure the evaluator can run the project from the stated directory without personal absolute paths. Review Git status before staging only intended Assignment_06 files; do not stage temporary backups, credentials or unrelated coursework. After committing and pushing the revised documentation, recheck the direct URL and submit the revised cover page via the LMS.

### References

- CDI College. BDA400 Assignment 6: Technical Analysis using R, Visualization Phase, pp. 1–8 (course assignment brief).
- Yahoo Finance, historical market data: https://finance.yahoo.com/
- R Project: https://www.r-project.org/
- Shiny: https://shiny.posit.co/
- Project sources: saved app.R and Phase 4 verification record; student approval dated December 30, 2026.
- AI assistance: ChatGPT 6.2 Sol Medium (OpenAI), model confirmed by the student; see the accompanying AI Assistance Declaration.
- GitHub integration evidence: student-provided staging screenshot and signed-in and signed-out repository screenshots for initial commit 4fbf975.
