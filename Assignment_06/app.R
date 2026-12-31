# BDA400 Assignment 6 - Technical Analysis using R, Visualization Phase
# Student: Shoumen Paul | CDI College | Data Analytics with Capstone
# Phase 3 dashboard; run from Assignment_06 with indicators/ present.
# Educational historical analysis only; no order execution or recommendations.

# ---- 1. Packages and verified Assignment 5 functions --------------------
required <- c("shiny", "ggplot2", "quantmod", "plotly", "xts", "zoo")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install/load missing packages: ", paste(missing, collapse = ", "))
library(shiny)
library(ggplot2)

indicator_env <- new.env(parent = globalenv())
for (name in c("sma", "ema", "rsi", "macd", "crossover", "crossunder")) {
  path <- file.path("indicators", paste0(name, ".R"))
  if (!file.exists(path)) stop("Missing file: ", path, ". Run from Assignment_06.")
  sys.source(path, envir = indicator_env)
}
ind <- indicator_env

# ---- 2. Data acquisition, validation and time aggregation --------------
validate_ohlcv <- function(d) {
  cols <- c("Date", "Open", "High", "Low", "Close", "Volume")
  if (!all(cols %in% names(d))) stop("CSV must have columns: ", paste(cols, collapse = ", "))
  d <- d[, cols, drop = FALSE]
  d$Date <- as.Date(as.character(d$Date), format = "%Y-%m-%d")
  for (nm in cols[-1]) d[[nm]] <- suppressWarnings(as.numeric(d[[nm]]))
  good <- !is.na(d$Date) & Reduce(`&`, lapply(d[cols[-1]], is.finite))
  dropped <- sum(!good)
  d <- d[good, , drop = FALSE]
  if (!nrow(d)) stop("No complete OHLCV observations.")
  if (anyDuplicated(d$Date)) stop("Duplicate trading dates; check the source.")
  if (any(d$Open <= 0 | d$Close <= 0 | d$Low <= 0 | d$High <= 0 |
          d$Volume < 0 | d$High < pmax(d$Open, d$Close, d$Low) |
          d$Low > pmin(d$Open, d$Close, d$High))) stop("Invalid OHLCV values.")
  d <- d[order(d$Date), , drop = FALSE]
  rownames(d) <- NULL
  attr(d, "dropped") <- dropped
  d
}

fetch_yahoo <- function(symbol, from, to) {
  z <- quantmod::getSymbols(symbol, src = "yahoo", from = from,
                            to = to + 1, auto.assign = FALSE)
  validate_ohlcv(data.frame(
    Date = as.Date(zoo::index(z)),
    Open = as.numeric(quantmod::Op(z)), High = as.numeric(quantmod::Hi(z)),
    Low = as.numeric(quantmod::Lo(z)), Close = as.numeric(quantmod::Cl(z)),
    Volume = as.numeric(quantmod::Vo(z))))
}

aggregate_bars <- function(d, timeframe) {
  if (timeframe == "Daily") return(d)
  if (timeframe == "Weekly") {
    key <- as.character(d$Date - (as.integer(format(d$Date, "%u")) - 1L))
  } else {
    key <- format(d$Date, "%Y-%m")
  }
  bars <- lapply(split(seq_len(nrow(d)), key), function(i) {
    data.frame(Date = d$Date[max(i)], Open = d$Open[min(i)],
               High = max(d$High[i]), Low = min(d$Low[i]),
               Close = d$Close[max(i)], Volume = sum(d$Volume[i]))
  })
  out <- do.call(rbind, bars)
  rownames(out) <- NULL
  out
}

# ---- 3. Indicator alignment and crossover rules ------------------------
# Assignment 5 SMA is compact. Pad the leading missing values, not the end.
aligned_sma <- function(x, period) {
  n <- length(x)
  if (n < period) return(rep(NA_real_, n))
  result <- ind$sma(x, period)
  if (length(result) != n - period + 1L) stop("Unexpected SMA output length.")
  c(rep(NA_real_, period - 1L), as.numeric(result))
}

calculate_indicators <- function(d, short, long, ema_n, rsi_n, fast, slow, sig) {
  x <- d$Close
  n <- length(x)
  d$SMA_short <- aligned_sma(x, short)
  d$SMA_long <- aligned_sma(x, long)
  d$EMA <- if (n >= ema_n) as.numeric(ind$ema(x, ema_n)) else rep(NA_real_, n)
  d$RSI <- if (n > rsi_n) as.numeric(ind$rsi(x, rsi_n)) else rep(NA_real_, n)
  d$MACD <- d$MACD_signal <- d$MACD_hist <- rep(NA_real_, n)
  if (n >= max(fast, slow, sig)) {
    m <- ind$macd(x, fast, slow, sig)
    d$MACD <- as.numeric(m$macd_line)
    d$MACD_signal <- as.numeric(m$signal_line)
    d$MACD_hist <- as.numeric(m$histogram)
  }

  # True crossings, not a new Buy/Sell on every bar above/below the other MA.
  # A first complete pair is warm-up because it has no previous valid pair.
  d$Signal <- rep("Warm-up", n)
  ready <- which(is.finite(d$SMA_short) & is.finite(d$SMA_long))
  if (length(ready) >= 2L) {
    up <- ind$crossover(d$SMA_short[ready], d$SMA_long[ready])
    down <- ind$crossunder(d$SMA_short[ready], d$SMA_long[ready])
    for (j in seq.int(2L, length(ready))) {
      if (ready[j] != ready[j - 1L] + 1L) next
      d$Signal[ready[j]] <- if (isTRUE(up[j] == "Up")) "Buy" else
        if (isTRUE(down[j] == "True")) "Sell" else "Hold"
    }
  }
  d
}

# ---- 4. Graphics (ggplot2 with Plotly interactive conversion) -----------
palette <- c("Short SMA" = "#2563eb", "Long SMA" = "#e58b13",
             "EMA" = "#8b5cf6", "Buy" = "#13865d", "Sell" = "#c4394c",
             "Hold" = "#8794a7", "MACD" = "#2563eb", "Signal line" = "#e58b13")
chart_theme <- theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(colour = "#e5eaf0"),
        axis.title.x = element_blank(), axis.text = element_text(colour = "#475569"),
        legend.position = "top", legend.title = element_blank(),
        plot.margin = margin(8, 12, 6, 8))

price_plot <- function(d, type, overlays, signals, holds, short, long, ema_n) {
  p <- ggplot(d, aes(x = Date))
  w <- if (nrow(d) > 1) max(0.5, median(as.numeric(diff(d$Date))) * 0.7) else 0.7
  if (type == "Candlestick") {
    d$Left <- d$Date - w / 2
    d$Right <- d$Date + w / 2
    d$Bottom <- pmin(d$Open, d$Close)
    d$Top <- pmax(d$Open, d$Close)
    d$Direction <- ifelse(d$Close >= d$Open, "Up", "Down")
    p <- ggplot(d, aes(x = Date)) +
      geom_segment(aes(xend = Date, y = Low, yend = High), colour = "#64748b", linewidth = 0.45) +
      geom_rect(aes(xmin = Left, xmax = Right, ymin = Bottom, ymax = Top, fill = Direction),
                colour = NA) +
      scale_fill_manual(values = c(Up = "#13865d", Down = "#c4394c"))
  } else if (type == "Area") {
    p <- p + geom_area(aes(y = Close), fill = "#dbeafe", alpha = 0.85) +
      geom_line(aes(y = Close), colour = "#234c85", linewidth = 0.65)
  } else {
    p <- p + geom_line(aes(y = Close), colour = "#234c85", linewidth = 0.75) +
      geom_point(aes(y = Close), colour = "#234c85", size = 0.6, alpha = 0.55)
  }
  if ("MA" %in% overlays) {
    p <- p + geom_line(aes(y = SMA_short, colour = "Short SMA"), linewidth = 0.75, na.rm = TRUE) +
      geom_line(aes(y = SMA_long, colour = "Long SMA"), linewidth = 0.75, na.rm = TRUE)
  }
  if ("EMA" %in% overlays) p <- p +
    geom_line(aes(y = EMA, colour = "EMA"), linewidth = 0.7, na.rm = TRUE)
  if (signals) {
    events <- d[d$Signal %in% c("Buy", "Sell"), , drop = FALSE]
    if (nrow(events)) {
      p <- p + geom_point(data = events, aes(y = Close, colour = Signal),
                          shape = 17, size = 3) +
        geom_text(data = events, aes(y = Close, label = Signal, colour = Signal),
                  vjust = -0.9, size = 3, show.legend = FALSE, check_overlap = TRUE)
    }
    if (holds) {
      h <- d[d$Signal == "Hold", , drop = FALSE]
      if (nrow(h)) p <- p + geom_point(data = h, aes(y = Close, colour = Signal),
                                      size = 1.1, alpha = 0.65)
    }
  }
  labels <- c(paste0("SMA ", short), paste0("SMA ", long), paste0("EMA ", ema_n),
              "Buy", "Sell", "Hold")
  names(labels) <- c("Short SMA", "Long SMA", "EMA", "Buy", "Sell", "Hold")
  p + scale_colour_manual(values = palette, labels = labels) +
    labs(y = "Market price (USD)") + chart_theme
}

rsi_plot <- function(d, period) {
  ggplot(d, aes(Date, RSI)) +
    geom_hline(yintercept = c(30, 70), colour = "#9ca3af", linetype = "dashed") +
    geom_line(colour = "#805ad5", linewidth = 0.7, na.rm = TRUE) +
    geom_point(colour = "#805ad5", size = 0.8, na.rm = TRUE) +
    scale_y_continuous(limits = c(0, 100), breaks = c(0, 30, 50, 70, 100)) +
    labs(y = paste0("RSI (", period, ")")) + chart_theme
}

macd_plot <- function(d) {
  ggplot(d, aes(Date)) +
    geom_hline(yintercept = 0, colour = "#94a3b8", linewidth = 0.4) +
    geom_col(aes(y = MACD_hist, fill = MACD_hist >= 0), alpha = 0.55, na.rm = TRUE) +
    scale_fill_manual(values = c("TRUE" = "#13865d", "FALSE" = "#c4394c"), guide = "none") +
    geom_line(aes(y = MACD, colour = "MACD"), linewidth = 0.7, na.rm = TRUE) +
    geom_line(aes(y = MACD_signal, colour = "Signal line"), linewidth = 0.7, na.rm = TRUE) +
    scale_colour_manual(values = palette) + labs(y = "MACD") + chart_theme
}

# ---- 5. User interface -------------------------------------------------
symbols <- c("Apple (AAPL)" = "AAPL", "Amazon (AMZN)" = "AMZN",
             "Alphabet (GOOGL)" = "GOOGL", "Microsoft (MSFT)" = "MSFT",
             "NVIDIA (NVDA)" = "NVDA")
metric <- function(label, id) div(class = "metric", div(class = "metric-label", label),
                                 div(class = "metric-value", textOutput(id, inline = TRUE)))
ui <- fluidPage(
  tags$head(tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
    tags$style(HTML("
      body{background:#f2f5f9;color:#182943;font-family:Arial,sans-serif}
      .container-fluid{max-width:1600px;padding:20px 24px}
      .masthead{background:#142943;color:#fff;border-radius:12px;padding:22px 26px;margin-bottom:18px}
      .masthead h1{font-size:27px;margin:0 0 7px;font-weight:700}
      .masthead p{margin:0;color:#c8d8eb;font-size:14px}
      .well{background:#fff;border:1px solid #d8e1ea;border-radius:10px;box-shadow:none}
      .well h4{font-size:15px;font-weight:bold;margin:14px 0 8px}
      .metric{background:#fff;border:1px solid #d8e1ea;border-radius:10px;padding:14px 15px;min-height:86px}
      .metric-label{color:#60718a;font-size:12px;font-weight:bold}
      .metric-value{font-size:24px;font-weight:bold;margin-top:7px;color:#193451}
      .chart-card{background:#fff;border:1px solid #d8e1ea;border-radius:10px;padding:16px;margin-top:14px;margin-bottom:14px}
      .chart-card h3{font-size:19px;margin:0 0 8px;font-weight:bold}
      .muted{color:#60718a;font-size:13px}
      .status{background:#eaf1fb;border-radius:7px;padding:9px 12px;margin-top:12px;color:#25446b}
      .btn-primary{background:#235c99;border-color:#235c99}
      .shiny-output-error-validation{color:#a02f40;padding:16px}
      .table{font-size:12px} .table>thead>tr>th{background:#eef3f8}
      @media(max-width:767px){.container-fluid{padding:10px}.metric{margin-bottom:8px}}
    "))),
  div(class = "masthead", h1("Portfolio technical analysis"),
      p("BDA400 · Assignment 6 | Shoumen Paul | Historical OHLCV and technical indicators")),
  sidebarLayout(
    sidebarPanel(width = 3,
      h4("Market data"),
      selectInput("symbol", "Stock", choices = symbols),
      radioButtons("source", "Data source", choices = c("Yahoo Finance" = "yahoo",
                   "Local historical CSV" = "csv"), selected = "yahoo"),
      conditionalPanel("input.source == 'csv'",
        fileInput("csv", "OHLCV CSV (selected stock)", accept = ".csv"),
        helpText("Columns: Date (YYYY-MM-DD), Open, High, Low, Close, Volume. Select the matching ticker above.")),
      dateRangeInput("dates", "Trading date range", start = "2025-01-01", end = "2025-12-31",
                     format = "yyyy-mm-dd", max = Sys.Date()),
      actionButton("load", "Load data", class = "btn-primary", width = "100%"),
      h4("Chart settings"),
      selectInput("timeframe", "Timeframe", c("Daily", "Weekly", "Monthly")),
      selectInput("chart", "Chart type", c("Line", "Candlestick", "Area")),
      checkboxGroupInput("overlays", "Technical indicators",
                         choices = c("Moving averages" = "MA", "EMA" = "EMA", "RSI" = "RSI", "MACD" = "MACD"),
                         selected = c("MA", "RSI", "MACD")),
      h4("Indicator periods (bars)"),
      fluidRow(column(6, numericInput("short", "Short SMA", 20, min = 2, max = 250, step = 1)),
               column(6, numericInput("long", "Long SMA", 50, min = 3, max = 300, step = 1))),
      fluidRow(column(6, numericInput("ema_n", "EMA", 12, min = 2, max = 250, step = 1)),
               column(6, numericInput("rsi_n", "RSI", 14, min = 2, max = 250, step = 1))),
      fluidRow(column(4, numericInput("fast", "MACD fast", 12, min = 2, max = 250)),
               column(4, numericInput("slow", "MACD slow", 26, min = 3, max = 300)),
               column(4, numericInput("sig", "Signal", 9, min = 2, max = 250))),
      h4("Signal annotations"),
      checkboxInput("signals", "Show Buy / Sell events", TRUE),
      checkboxInput("holds", "Also mark Hold bars", FALSE),
      helpText("Buy/Sell = actual SMA crossover. Warm-up is not a signal. Historical educational rules only.")
    ),
    mainPanel(width = 9,
      fluidRow(column(3, metric("Last close (USD)", "last_close")),
               column(3, metric("Period price change", "change")),
               column(3, metric("Displayed bars", "observations")),
               column(3, metric("Buy / Sell events", "events"))),
      div(class = "status", textOutput("status")),
      div(class = "chart-card", h3(textOutput("chart_title", inline = TRUE)),
          p(class = "muted", "Scroll or drag to zoom; double-click to reset. Indicator windows use displayed bars."),
          plotly::plotlyOutput("chart_plot", height = "730px"),
          textOutput("warmup")),
      div(class = "chart-card", fluidRow(
        column(8, h3("Recent indicator values and signals"), p(class = "muted", "Latest 15 bars; download to view all observations.")),
        column(4, downloadButton("download", "Export CSV", class = "btn-default"))),
        div(style = "overflow-x:auto;", tableOutput("recent"))),
      p(class = "muted", "Price change uses unadjusted closing prices; it excludes dividends, costs and portfolio holdings. No trading orders are placed.")
    )
  )
)

# ---- 6. Server: data, validation, reactive plots and export --------------
server <- function(input, output, session) {
  # Fetch only on Load data (or the first app load). Changing visualization
  # controls does not repeatedly request Yahoo data.
  loaded <- eventReactive(input$load, {
    validate(need(length(input$dates) == 2 && all(!is.na(input$dates)) &&
                    input$dates[1] <= input$dates[2], "Choose a valid date range."))
    result <- tryCatch({
      if (input$source == "yahoo") {
        fetch_yahoo(input$symbol, input$dates[1], input$dates[2])
      } else {
        if (is.null(input$csv)) stop("Select a historical CSV, then click Load data.")
        validate_ohlcv(read.csv(input$csv$datapath, stringsAsFactors = FALSE))
      }
    }, error = function(e) e)
    validate(need(!inherits(result, "error"),
                  if (inherits(result, "error")) paste("Data load failed:", conditionMessage(result)) else ""))
    dropped <- attr(result, "dropped")
    result <- result[result$Date >= input$dates[1] & result$Date <= input$dates[2], , drop = FALSE]
    validate(need(nrow(result) > 0, "No trading records in the selected date range."))
    list(data = result, symbol = input$symbol, source = if (input$source == "yahoo")
      "Yahoo Finance" else paste("Local CSV:", input$csv$name), dropped = dropped,
      dates = input$dates)
  }, ignoreNULL = FALSE)

  calculated <- reactive({
    raw <- loaded()
    periods <- c(input$short, input$long, input$ema_n, input$rsi_n,
                 input$fast, input$slow, input$sig)
    validate(need(length(periods) == 7 && all(is.finite(periods)) &&
                    all(periods >= 2 & periods <= 300 & periods == floor(periods)),
                  "All indicator periods must be integers from 2 to 300."),
             need(input$short < input$long, "Short SMA must be less than long SMA."),
             need(input$fast < input$slow, "MACD fast must be less than MACD slow."))
    d <- aggregate_bars(raw$data, input$timeframe)
    calculate_indicators(d, input$short, input$long, input$ema_n,
                         input$rsi_n, input$fast, input$slow, input$sig)
  })

  output$last_close <- renderText({ d <- calculated(); sprintf("$%.2f", tail(d$Close, 1)) })
  output$change <- renderText({
    d <- calculated()
    if (nrow(d) < 2) return("N/A")
    sprintf("%+.2f%%", 100 * (tail(d$Close, 1) / d$Close[1] - 1))
  })
  output$observations <- renderText(format(nrow(calculated()), big.mark = ","))
  output$events <- renderText({
    d <- calculated(); paste(sum(d$Signal == "Buy"), sum(d$Signal == "Sell"), sep = " / ")
  })
  output$status <- renderText({
    raw <- loaded()
    d <- calculated()
    pending <- !identical(as.character(input$dates), as.character(raw$dates)) ||
      input$symbol != raw$symbol ||
      (input$source == "yahoo") != identical(raw$source, "Yahoo Finance")
    paste0(raw$source, " | ", raw$symbol, " | ", format(min(d$Date)), " to ",
           format(max(d$Date)), " | ", nrow(raw$data), " daily rows; ",
           nrow(d), " ", tolower(input$timeframe), " bars",
           if (raw$dropped > 0) paste0(" | ", raw$dropped, " incomplete source rows excluded") else "",
           if (pending) " | Data settings changed: click Load data to apply." else "")
  })
  output$chart_title <- renderText(paste(loaded()$symbol, "—", input$timeframe, input$chart, "chart"))
  output$warmup <- renderText({
    d <- calculated()
    msg <- c(paste(sum(d$Signal == "Warm-up"), "warm-up bars;", sum(d$Signal == "Hold"), "Hold bars."))
    if (all(is.na(d$SMA_long))) msg <- c(msg, "Long SMA unavailable: extend range or shorten periods.")
    if ("RSI" %in% input$overlays && all(is.na(d$RSI))) msg <- c(msg, "RSI needs more bars.")
    if ("MACD" %in% input$overlays && all(is.na(d$MACD))) msg <- c(msg, "MACD needs more bars.")
    paste(msg, collapse = " ")
  })

  output$chart_plot <- plotly::renderPlotly({
    d <- calculated()
    p <- price_plot(d, input$chart, input$overlays, input$signals, input$holds,
                    input$short, input$long, input$ema_n)
    panels <- list(plotly::ggplotly(p))
    if ("RSI" %in% input$overlays && any(is.finite(d$RSI)))
      panels <- c(panels, list(plotly::ggplotly(rsi_plot(d, input$rsi_n))))
    if ("MACD" %in% input$overlays && any(is.finite(d$MACD)))
      panels <- c(panels, list(plotly::ggplotly(macd_plot(d))))
    k <- length(panels)
    chart <- if (k == 1L) panels[[1]] else plotly::subplot(
      panels, nrows = k, shareX = TRUE, titleY = TRUE, margin = 0.045,
      heights = if (k == 2L) c(0.68, 0.32) else c(0.56, 0.22, 0.22))
    chart <- plotly::layout(chart, hovermode = "closest",
                            legend = list(orientation = "h", x = 0, y = 1.03),
                            margin = list(t = 85, l = 75, r = 20, b = 55))
    plotly::config(chart, displaylogo = FALSE, scrollZoom = TRUE)
  })
  output$recent <- renderTable({
    d <- calculated()
    tbl <- tail(d[, c("Date", "Close", "SMA_short", "SMA_long", "EMA", "RSI",
                      "MACD", "Signal")], 15)
    tbl$Date <- format(tbl$Date)
    tbl
  }, digits = 2, na = "—", striped = TRUE, bordered = FALSE, spacing = "xs")
  output$download <- downloadHandler(
    filename = function() paste0(loaded()$symbol, "_", tolower(input$timeframe), "_indicators.csv"),
    content = function(file) {
      d <- calculated()
      d$Symbol <- loaded()$symbol
      d$Data_source <- loaded()$source
      d$Timeframe <- input$timeframe
      write.csv(d, file, row.names = FALSE, na = "")
    }
  )
}

# ---- 7. Launch app -----------------------------------------------------
shinyApp(ui, server)
