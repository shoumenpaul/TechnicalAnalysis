# BDA400 A05 – Finalization and submission

Student: Shoumen Paul. Date: December 27, 2026.

## Verified progress
- Nine required signatures matched in preparation; 42/42 automated tests passed in the student's RStudio.
- Five historical market symbols, 250 daily observations and 53 weekly observations each; successful observation-count assertions.
- The 13 spreadsheet spot checks matched in the student's Google Sheets.
- Manual verification calculations and corrected MACD and regression documentation reviewed.
- Eight historical market output files plus R_Test_Results.csv were listed in RStudio. This confirms file presence; inspect their content and chart readability locally.
- The GitHub Assignment_05 folder has not yet been committed/pushed or verified for instructor access.

## Install the updated documents without overwriting the verified project
1. Extract this finalization package to a temporary location. Copy the revised report, cover, verification evidence PDF and AI assistance record into your existing Assignment_05 folder. Do NOT re-extract the original preparation ZIP over the verified files.
2. If you keep old preparation PDFs/AI notes, archive them outside the submission folder or replace them deliberately with the updated versions. The final cover and report filenames follow the name-course-assignment convention with descriptive suffixes.
3. Keep the local generated historical OHLCV CSVs, all eight market outputs, R_Test_Results.csv, the completed Manual_Spot_Check.md, screenshots and the R scripts.
4. On the Google Sheets Spot checks tab, update the outdated pending-test note to “Reference values were independently computed in Python and verified in Google Sheets. All 42 RStudio tests passed.” Export the updated workbook as .xlsx and preserve it in verification if desired. The screenshot in the evidence PDF retains its original note as authentic evidence.
5. Complete the model label and personal reflection in the AI assistance record. Inspect every generated chart and spot-check the CSV files. Retain your original screenshot showing 42/42 PASS with this package; it was reviewed in chat, but its original image could not be embedded in the evidence PDF.

## Final review: five minutes
- [ ] Confirm the 5 historical CSVs are present with headers and expected rows.
- [ ] Open the two chart PDFs and confirm all five symbols and readable legends.
- [ ] Confirm the daily and weekly CSVs and actual R_Test_Results.csv open correctly.
- [ ] Save the completed manual verification and the updated verification workbook.
- [ ] Review report and declaration; add actual submission date/link if needed.
- [ ] Keep the real screenshot showing 42/42 PASS in evidence; remove no genuine troubleshooting evidence.
- [ ] Confirm no unrelated/private material is staged.

## GitHub
From the TechnicalAnalysis repository root, use Git Bash or RStudio Terminal:

```bash
git status
git add Assignment_05
git diff --cached --stat
git commit -m "Complete BDA400 Assignment 5 technical indicators"
git push origin main
```

Check the staged list BEFORE committing; do not stage Assignment_02/phase8_outputs.zip or unrelated files. The repository path observed in the prior assignment is https://github.com/shoumenpaul/TechnicalAnalysis; the intended folder path is https://github.com/shoumenpaul/TechnicalAnalysis/tree/main/Assignment_05. Verify that this link opens and instructor access is configured. If the link changes, update the cover to the actual location.

## LMS
The instructor requires an organized repository and a cover page with student name, title and repository link. Upload the final cover according to the LMS instructions, and submit any additional requested report or archive. If complete ZIP is required, create it from the actual verified local Assignment_05 project, not this supplementary finalization bundle. Keep a copy of the submitted files and verify the LMS receipt.

**Status:** Development and numerical verification complete; final document review, chart/CSV content review, GitHub push and access check, and LMS submission pending.
