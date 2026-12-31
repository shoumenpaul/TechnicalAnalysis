# BDA400 Assignment 6 — Technical Analysis using R, Visualization Phase

## Student Information

| Field | Details |
|---|---|
| Student | Shoumen Paul |
| Institution | CDI College |
| Program | Data Analytics with Capstone |
| Course | BDA400 — Data Science Tools and Techniques |
| Assignment | 6 — Visualization Phase |
| Development environment | R 4.6.2 and RStudio |

## Project Overview

This project implements an interactive portfolio technical analysis dashboard using R Shiny. It retrieves historical stock market data, displays interactive financial charts, calculates technical indicators and generates educational trading signals.

## Objectives

- Retrieve and visualize historical stock market data.
- Provide interactive stock, date range and timeframe controls.
- Support multiple financial chart types.
- Display configurable SMA, EMA, RSI and MACD indicators.
- Generate Buy, Sell and Hold signals using moving average crossover rules.
- Independently verify signal classifications and numerical calculations.

## Data Source

Historical stock market data is retrieved from Yahoo Finance. The verified baseline uses 250 daily Apple (AAPL) observations covering January 2 to December 31, 2025.

## Technical Indicators

| Indicator | Baseline configuration |
|---|---|
| Short SMA | 20 periods |
| Long SMA | 50 periods |
| EMA | 12 periods |
| RSI | 14 periods |
| MACD | 12, 26, 9 |

## Trading Rules

A Buy event occurs when the short SMA crosses above the long SMA. A Sell event occurs when the short SMA crosses below the long SMA. Hold applies when neither crossover occurs. Warm-up observations are classified separately when sufficient comparison data are unavailable.

The implementation detects actual crossover events rather than repeatedly classifying every observation above or below the long moving average as a new trading event.

## Verified Results

| Measure | Result |
|---|---:|
| Trading observations | 250 |
| Last closing price | USD 271.86 |
| Period price change | 11.49% |
| Buy events | 2 |
| Sell events | 1 |
| Hold observations | 197 |
| Warm-up observations | 50 |
| Independent functional test groups | 7/7 passed |
| Signal classification agreement | 250/250 |

Verified crossover events:

- June 6, 2025 — Buy
- June 16, 2025 — Sell
- July 11, 2025 — Buy

## Running the Dashboard

Open the Assignment_06 directory in RStudio and ensure all dependencies referenced in app.R are installed.

The core assignment packages include shiny, ggplot2 and quantmod.

Run:

```r
shiny::runApp("app.R")
```

## Independent Verification

From the Assignment_06 working directory, execute:

```r
source("tests/test_trading_signals.R")
```

Supporting evidence is stored in the tests and Screenshots directories.

## Limitations

The analysis uses historical market data and educational trading rules. Moving average crossovers are lagging indicators and may produce false signals. The dashboard does not establish future investment performance or account for transaction costs.

## AI Assistance

ChatGPT was used to support development, troubleshooting, verification planning and documentation. The student executed the R scripts, reviewed the results and verified the dashboard behavior.

## References

- CDI College. BDA400 Assignment 6 — Technical Analysis using R, Visualization Phase.
- Yahoo Finance: https://finance.yahoo.com/
- R Project: https://www.r-project.org/
- Shiny documentation: https://shiny.posit.co/