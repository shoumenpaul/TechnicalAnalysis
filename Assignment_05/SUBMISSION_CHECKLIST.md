# Final submission checklist — student action required

The instructor requires separate R scripts, brief explanatory PDF or Word file, all work in the repository, and an LMS cover page with student, title, repository location (p. 20).

## Before submission
- [ ] Copy Assignment_05 into TechnicalAnalysis repository; use the existing RStudio project.
- [ ] Re-run A02 import or copy the original A02 historical data CSVs (5 symbols, 250 rows per symbol).
- [ ] Run tests/test_indicators.R. Verify all 42 tests. Investigate failures; do not edit expected values to conceal errors.
- [ ] Run run_analysis() for daily Close and weekly Close. Review indicators, signal/filter outputs, and charts.
- [ ] Open the XLSX in Google Sheets or Excel; confirm all 13 checks match. Complete the manual spot-check notes.
- [ ] Capture your authentic screenshots (see evidence/SCREENSHOT_GUIDE.md).
- [ ] Review every R function and the report; resolve any instructor-test discrepancies over pseudocode requirements.
- [ ] Finalize AI_Assistance_and_Reflection.md, truthfully naming verified model label and personal checks.
- [ ] Confirm actual GitHub folder URL, branch and access. Update cover/report if URL differs.
- [ ] Stage only Assignment_05. Example from TechnicalAnalysis root:
  ```bash
  git status
  git add Assignment_05
  git diff --cached --stat
  git commit -m "Complete BDA400 Assignment 5 technical indicators"
  git push
  ```
- [ ] Open the repository on GitHub and confirm Assignment_05 files open; ensure evaluator has access.
- [ ] Upload the College-named cover PDF (or instructor-preferred file type) through the LMS before Session 10.
- [ ] If the LMS requests a complete ZIP, zip the final locally verified Assignment_05 folder using the naming convention PaulShoumen_BDA400_A05.zip. Do not upload the initial preparation ZIP as if local verification were complete.

## Rubric coverage
| Criterion | Marks | Evidence |
|---|---:|---|
| SMA | 5 | sma.R, TC01, TC15–17 |
| EMA | 10 | ema.R, TC02, TC18–19 |
| MACD | 15 | macd.R, TC03–05, TC20–21 |
| Standard deviation | 15 | stdev.R, TC06, TC22–23 |
| Linear regression | 15 | linreg.R, TC07–09, TC24–26 |
| RSI | 10 | rsi.R, TC10, TC27–30 |
| StochRSI | 10 | stoch_rsi.R, TC11–12, TC31–32 |
| Crossover | 5 | crossover.R, TC13, TC33, TC35, TC37 |
| Crossunder | 5 | crossunder.R, TC14, TC34, TC36 |
| Code accuracy/functionality | 10 | suite TC01–42, reference workbook, source filters, README |
| Total | 100 | Coverage mapped; grader determines marks. |
