# Independent manual verification

Illustrative sample: 45, 50, 48, 55, 52, 49, 58, 60, 65, 62, 57, 59, 61, 54, 56.
The following table records independently verified manual
calculations and their comparison with expected reference values.

| Test | Method | Expected | Student observed |
|---|---|---:|---|
| SMA3, observation 3 | (45 + 50 + 48)/3 | 47.666666667 | 47.666667 |
| EMA3, observation 2 | 45 + (50-45)*2/(3+1) | 47.5 | 47.5 |
| MACD, observation 2 | 47.5 - (45 + (50-45)*2/(5+1)) | 0.833333333 | 0.833333333 |
| MACD signal, observation 2 | 0 + 0.833333333*2/(2+1) | 0.555555556 | 0.555555556 |
| MACD histogram, observation 2 | 0.833333333 - 0.555555556 | 0.277777778 | 0.277777778 |
| Population SD, simple 1:4 | sqrt((2.25+0.25+0.25+2.25)/4) | 1.118033989 | 1.118034 |
| Regression straight line | x=1:3, y=3,5,7; slope=2, intercept=1 | slope 2 | Slope = 2; intercept = 1 |
| RSI5, observation 6 | first avg gain=2.4; first avg loss=1.6; update gain=1.92, loss=1.88; 100-100/(1+1.92/1.88) | 50.526315789 | 50.526316 |
| Crossover, observation 4 | 48<=50, then 55>50 | Up | Up |
| Crossunder, observation 3 | 50>=50, then 48<50 | True | True |

  
**Conclusion:** The manual spot-check calculations were performed independently using arithmetic expressions in RStudio and compared with the expected reference values. Incorrectly transcribed checkpoint values were identified and corrected. The initial linear regression syntax error was resolved by defining the independent and dependent numeric vectors separately. The corrected manual results matched the expected values within the applicable numerical precision. Additionally, all 42 automated RStudio tests passed, and all 13 independent Google Sheets verification checkpoints matched their reference values.

**Verification status:** PASS — after confirming all corrected manual results.

**Student verification date:** December 27, 2026.
