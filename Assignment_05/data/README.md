# Data provenance
The earlier A02 report identifies the 2025 Yahoo Finance download through quantmod; five symbols AAPL, MSFT, GOOGL, AMZN, NVDA, 250 daily trading observations each. The original OHLCV CSVs could not be accessed during preparation. Run import_assignment02.R from the project root to export them or copy verified prior exports (one CSV per ticker) into this directory.
data/demo/ contains mathematical synthetic price and volume fixtures. Their weekday dates include days when exchanges may be closed; they are not genuine market observations and must only be used with demo=TRUE.
