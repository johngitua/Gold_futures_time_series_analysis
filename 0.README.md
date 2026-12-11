# Gold Futures Time Series Analysis & Quantitative Risk Modelling

## 1. Project Overview

This project investigates the historical price movements, volatility patterns, forecasting behaviour, and extreme downside risks of **Gold Futures (GC=F)** using financial time series analysis in R.

Historical daily price data was obtained from Yahoo Finance using the quantmod package, from **January 2010**.

The analysis combines statistical modelling, volatility forecasting, and Extreme Value Theory (EVT) to understand the behaviour of gold prices and quantify potential financial losses under extreme market conditions.

---

## 2. Project Objectives

- Examine historical Gold Futures price movements.
- Calculate and analyze daily logarithmic returns.
- Investigate stationarity, autocorrelation, and return distributions.
- Develop ARIMA models to investigate return dynamics.
- Apply GARCH modelling to capture volatility clustering.
- Generate a one-year-ahead price forecast.
- Apply Extreme Value Theory to model extreme downside risks.
- Estimate Value at Risk (VaR) and Expected Shortfall (ES).

---

## 3. Tools and Technologies

| Tool / Package | Application |
| :--- | :--- |
| **R Programming** | Statistical analysis and modelling |
| **RStudio** | Development environment |
| **quantmod** | Financial data acquisition |
| **tidyverse** | Data manipulation |
| **tseries** | Stationarity and normality tests |
| **forecast** | ARIMA modelling |
| **urca** | Unit root testing |
| **rugarch** | GARCH volatility modelling |
| **FinTS** | ARCH effect testing |
| **POT** | Generalized Pareto Distribution modelling |
| **PerformanceAnalytics** | Financial risk analysis |

---

## 4. Dataset Description

- **Data Source:** Yahoo Finance
- **Financial Instrument:** Gold Futures (GC=)
- **Frequency:** Daily
- **Study Period:** January 2010 – January 2026 *(based on the reported analysis output)*

The dataset contains historical gold futures prices. Daily logarithmic returns were calculated using:

$$r_t = \ln\left(\frac{P_t}{P_{t-1}}\right)$$

Where:
- $r_t$ = Daily logarithmic return
- $P_t$ = Current day's price
- $P_{t-1}$ = Previous day's price

---

## 5. Methodology

### 5.1 Data Acquisition and Cleaning
- Retrieved historical Gold Futures data from Yahoo Finance.
- Extracted the relevant price series.
- Handled missing observations.
- Removed invalid and non-finite values.
- Calculated daily logarithmic returns.

### 5.2 Exploratory Data Analysis (EDA)
Examined historical price trends, return movements, distributions and autocorrelation structures. Visualizations included:
- Historical gold price trends.
- Daily logarithmic returns.
- Return distribution.
- ACF and PACF plots.

### 5.3 Statistical Testing
Applied the following statistical tests:
- **Augmented Dickey-Fuller (ADF):** Tested for stationarity in price and return series.
- **Jarque-Bera:** Tested whether returns followed a normal distribution.
- **Ljung-Box:** Examined residual autocorrelation.
- **ARCH LM:** Investigated conditional heteroscedasticity.

### 5.4 ARIMA Modelling
- Used auto.arima() to identify an appropriate ARIMA specification for the return series.
- The selected model was **ARIMA(5,1,0)**.
- Residual diagnostics were performed to assess the adequacy of the model.

### 5.5 GARCH Volatility Modelling
Applied a **GARCH(1,1)** model with a Student-$t$ error distribution to capture time-varying volatility and accommodate heavy-tailed financial returns. The model estimates conditional variance using:

$$\sigma_t^2 = \omega + \alpha_1\epsilon_{t-1}^2 + \beta_1\sigma_{t-1}^2$$

Where:
- $\omega$ = Constant variance component
- $\alpha_1$ = Reaction to new market information
- $\beta_1$ = Persistence of previous volatility

### 5.6 One-Year-Ahead Forecasting
- Used the fitted GARCH model to generate forecasts over **252 steps**, representing approximately one trading year.
- Forecasted logarithmic returns were converted into estimated future gold prices.

### 5.7 Extreme Value Theory (EVT)
- Applied the **Peaks Over Threshold (POT)** approach using the **Generalized Pareto Distribution (GPD)**.
- The 95th percentile of the negated standardized residuals was selected as the threshold for modelling extreme downside observations.

### 5.8 Financial Risk Measurement
Estimated two major risk measures at the **1% tail probability**:
- **Value at Risk (VaR):** Estimates the loss threshold associated with the worst 1% of observations.
- **Expected Shortfall (ES):** Estimates the average loss conditional on exceeding the VaR threshold.

---

## 6. Key Findings and Results

### Stationarity and Distribution
- Gold Futures prices exhibited non-stationary behaviour.
- Daily logarithmic returns were stationary according to the ADF test.
- The Jarque-Bera test produced a statistic of approximately 5,293.7 and a $p$-value below 2.2e-16.
- The normality assumption was rejected, indicating significant departures from a normal return distribution.

### ARIMA Results
- The selected ARIMA model was **ARIMA(5,1,0)**.
- Residual diagnostics indicated remaining autocorrelation and volatility patterns, demonstrating the limitations of modelling financial returns using an ARIMA model alone.

### GARCH Results
The fitted GARCH(1,1) model produced the following parameter estimates:

| Parameter | Estimate |
| :--- | :--- |
| **Alpha ($\alpha$)** | 0.033814 |
| **Beta ($\beta$)** | 0.957760 |
| **Alpha + Beta** | 0.991574 |
| **Student-t Shape** | 4.228666 |

- The high combined $\alpha + \beta$ value indicates persistent conditional volatility.
- The Student-$t$ distribution accommodates the heavy-tailed characteristics observed in gold returns.

### Forecasting Results
- The one-year-ahead forecast generated an upward projected price trajectory, beginning around **$4,500** and approaching **$5,000**.
- *This represents a model-based projection under the fitted historical dynamics, not a guaranteed future market outcome.*

### Extreme Risk Results

| Risk Measure | Estimated Value | Confidence Level |
| :--- | :--- | :--- |
| **Daily VaR** | 9.41% | 99% |
| **Expected Shortfall** | 9.99% | 99% |

- The estimates suggest substantial downside tail risk in Gold Futures.
- At the 99% confidence level, the estimated daily loss threshold is approximately **9.41%**, while the estimated average loss beyond that threshold is approximately **9.99%**.
- *Note: These are the reported model estimates. They depend on the fitted distribution, threshold selection, and tail-risk assumptions.*

---

## 7. Visualizations

The following figures illustrate the major stages of the analysis:

### Gold Futures Price Trend
![Gold Price](1.gold_price_trend.png)

### Log Returns
![Log Returns](2.log_returns.png)

### Return Distribution
![Return Distribution](3.return_distribution.png)

### Autocorrelation and Partial Autocorrelation
![Autocorrelation and Partial autocorrelation](4.acf_pacf.png)

### Arima Residual Diagnostics
![Arima Diagnostics](5.arima_diagnostics.png)

### GARCH Volatility
![GARCH Volatility](6.garch_volatility.png)

### One-Year Forecast
![Price Forecast](7.price_forecast.png)
## 8. Key Insights

The analysis demonstrates several important characteristics of Gold Futures:

1. Historical gold prices exhibit non-stationary behaviour, while their logarithmic returns are stationary.
2. Gold returns exhibit volatility clustering, meaning periods of high volatility tend to be followed by further high-volatility periods.
3. The normal distribution does not adequately describe the extreme movements observed in gold returns.
4. GARCH modelling provides a framework for estimating time-varying volatility.
5. Extreme Value Theory provides an additional approach to quantifying potential losses beyond conventional volatility modelling.
6. Combining volatility modelling and extreme risk analysis provides a broader understanding of commodity market risk.

---

## 9. Limitations

- Financial market behaviour can change over time, potentially reducing the reliability of historical model estimates.
- Forecasts are dependent on the model specification and historical observations.
- The selected ARIMA and GARCH specifications require further diagnostic validation.
- Extreme Value Theory estimates depend on threshold selection and the adequacy of the fitted tail distribution.
- The analysis does not incorporate all macroeconomic factors influencing gold prices.

---

## 10. Repository Structure

```text
gold-futures-time-series-analysis/
│
├── README.md
│
├── R/
│   └── time_series_analysis.R
│
├── outputs/
│   ├── figures/
│   │   ├── gold_price_trend.png
│   │   ├── log_returns.png
│   │   ├── return_distribution.png
│   │   ├── acf_pacf.png
│   │   ├── arima_diagnostics.png
│   │   ├── garch_volatility.png
│   │   └── price_forecast.png
│   │
│   └── reports/
│       └── analysis_report.pdf
│
└── .gitignore
