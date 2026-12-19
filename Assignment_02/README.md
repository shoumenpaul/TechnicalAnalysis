# Assignment 2 – Technical Analysis Using R

## Preliminary Stage

| Field | Details |
|---|---|
| Student Name | Shoumen Paul |
| Institution | CDI College |
| Program | Data Analytics with Capstone |
| Course Code | BDA400 |
| Assignment | A02 |
| Assignment Weight | 5% |

## Introduction

This assignment represents the preliminary stage of a
three-stage technical analysis project using R.

The purpose is to establish a reproducible analytical
environment, collect historical stock market data,
calculate descriptive statistics and present the
results through appropriate visualizations.

## Assignment Objectives

1. Configure Git and GitHub for version control.
2. Install and configure R and RStudio.
3. Install the required technical analysis packages.
4. Create a text file containing stock symbols.
5. Develop a function to import historical stock data.
6. Develop functions to calculate statistical measures.
7. Display stock data and statistical results.
8. Generate financial data visualizations.
9. Document and verify the analytical workflow.

## Planned Stock Portfolio

| Symbol | Company |
|---|---|
| AAPL | Apple Inc. |
| MSFT | Microsoft Corporation |
| GOOGL | Alphabet Inc. |
| AMZN | Amazon.com Inc. |
| NVDA | NVIDIA Corporation |

## Required R Packages

- quantmod
- TTR

## Supporting R Packages

- xts
- zoo
- ggplot2

## Planned R Functions

| Function | Purpose |
|---|---|
| load_stock_data() | Import historical stock market data |
| calculate_mode() | Calculate statistical mode |
| calculate_statistics() | Compute descriptive statistics |
| display_stock_data() | Display imported stock data |
| display_statistics() | Display statistical summaries |
| plot_stock_prices() | Visualize historical stock prices |
| plot_moving_average() | Visualize moving averages |

## Statistical Measures

- 20-Day Simple Moving Average
- Arithmetic Mean
- Statistical Mode
- Median
- Standard Deviation

## Planned Deliverables

| File or Folder | Description |
|---|---|
| portfolio.txt | Individual stock symbols |
| 01_load_and_statistics.R | Data import and statistical functions |
| 02_display_and_visualization.R | Display and visualization functions |
| Report/ | Assignment report and supporting documentation |
| Outputs/ | Generated charts and statistical results |

## Analysis Period

- Start Date – January 1, 2025
- End Date – December 31, 2025
- Frequency – Daily trading observations
- Data Source – Yahoo Finance
- Price Variable – Adjusted Closing Price
- Currency – USD

## Implementation Status

Project initialization and repository configuration
are in progress.

Execution instructions and validated analytical results
will be added following implementation and testing.

## Data Display and Visualization

Customized R functions were developed to display historical stock data and calculated descriptive statistics for AAPL, MSFT, GOOGL, AMZN, and NVDA.

The analysis covers daily trading observations from January 1 to December 31, 2025, using historical stock data obtained through Yahoo Finance.

The visualization workflow includes:

- Customized historical stock data tables.
- Descriptive statistical summaries.
- Historical stock price charts.
- Twenty-day simple moving average charts.
- Normalized stock performance comparisons.
- Stock price distribution box plots.
- Standard deviation comparisons.

The charts are exported as high-resolution PNG images at 300 DPI. A combined PDF chart collection and a CSV statistical summary are also generated.

### Execution Instructions

From the TechnicalAnalysis RStudio project, run:

```r
source("Assignment_02/02_display_and_visualization.R")

p8 <- prepare_display()

display_stock(p8)

display_statistics(p8)

draw_chart(p8, "AAPL")

files8 <- export_phase8(p8)
```

The output files are stored in the `Assignment_02/phase8_outputs` directory.

The workflow includes validation checks for the portfolio size, trading observations, moving average calculations, normalized price indices, and exported files.
---

**Author:** Shoumen Paul

**Course:** BDA400 – Data Science Tools and Techniques
