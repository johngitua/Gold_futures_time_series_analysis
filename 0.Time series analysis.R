# ==============================================================================
# SCRIPT: TIME SERIES ANALYSIS OF GOLD FUTURES (GC=F)
# OBJECTIVE: Model price volatility, forecast future prices, and estimate risk.
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Load Libraries
# ------------------------------------------------------------------------------
# We load specific packages to handle financial data, time series models, and plotting. # nolint

library(quantmod)           # For downloading financial data from Yahoo Finance.
library(tidyverse)          # For data manipulation (dplyr, ggplot2, etc.).
library(tseries)            # For standard time series tests (ADF test, Jarque-Bera).
library(forecast)           # For ARIMA modelling and auto-selection tools.
library(rugarch)            # For GARCH volatility modelling (the core package).
library(FinTS)              # Financial Time Series package (used for ARCH LM tests).
library(xts)                # Extensible Time Series: handles date-indexed data efficiently.
library(POT)                # Peaks-Over-Threshold: for Extreme Value Theory (EVT).
library(PerformanceAnalytics) # For advanced charting and risk metrics.
library(urca)               # For Unit Root and Cointegration tests (advanced stationarity).

# Create output directory
dir.create("outputs/figures",
           recursive = TRUE,
           showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 2. Download + Clean Data
# ------------------------------------------------------------------------------
symbol <- "GC=F"            # The ticker symbol for Gold Futures on Yahoo Finance.
from <- as.Date("2010-01-01") # The start date for our data analysis.

# fetch the data into an object named "GC=F" in the global environment.
getSymbols(symbol, src="yahoo", from=from, auto.assign=TRUE)

# Extract only the Adjusted Close price using Ad().
# 'get(symbol)' retrieves the data object by its string name.
x <- Ad(get(symbol))
colnames(x) <- "price"      # Rename the column to simply "price" for easier coding.

# --- STRONG CLEANING PIPELINE ---
# Financial data often has gaps (holidays) or errors (NAs). We must clean it.

x <- na.locf(x)             # "Last Observation Carried Forward": Fills NAs with the previous day's price.
x <- na.locf(x, fromLast = TRUE) # If the first observation is NA, fill it backward from the next valid one.
x <- na.omit(x)             # Remove any remaining rows that still contain NAs.
x <- x[is.finite(x$price), ] # Remove any values that are infinite (e.g., division by zero errors).

# Safety check: Stop the script immediately if any NAs remain.
stopifnot(!anyNA(x))

# ------------------------------------------------------------------------------
# 3. Compute Log Returns
# ------------------------------------------------------------------------------
# We use Log Returns instead of prices because prices are non-stationary (they trend).
# Formula: r_t = ln(Price_t) - ln(Price_t-1)

r <- diff(log(x$price))     # Calculate the difference of the log prices.
r <- na.omit(r)             # The first value becomes NA (cannot diff the first day), so remove it.
r <- r[is.finite(r)]        # Ensure no infinite returns exist.
colnames(r) <- "ret"        # Rename column to "ret".
stopifnot(!anyNA(r))        # Safety check again.

# ------------------------------------------------------------------------------
# 4. Exploratory Analysis (EDA)
# ------------------------------------------------------------------------------
# Visual inspection of the data structure.

png("outputs/figures/gold_price_trend.png",
    width = 1200, height = 700, res = 120)

chart_Series(x, name="Gold Futures Price (GC=F)")  # Plots the price trend (non-stationary).

dev.off()

png("outputs/figures/log_returns.png",
    width = 1200, height = 700, res = 120)

chart_Series(r, name="Log Returns")                # Plots returns (looks like noise/heartbeat).

dev.off()
# Return distribution
png("outputs/figures/return_distribution.png",
    width = 1200, height = 700, res = 120)

hist(
  as.numeric(r),
  breaks = 50,
  probability = TRUE,
  main = "Distribution of Gold Futures Log Returns",
  xlab = "Daily log return (%)"
)

dev.off()
# --- Autocorrelation Plots ---
# par(mfrow=c(2,2)) splits the plot window into a 2x2 grid.
png("outputs/figures/acf_pacf.png",
    width = 1200, height = 1000, res = 120)

par(mfrow=c(2,2))

acf(r, main="ACF Returns")       # Auto-Correlation Function: Is today's return correlated with yesterday's?
pacf(r, main="PACF Returns")     # Partial ACF: Helps identify the order for AR/MA models.

# IMPORTANT: Checking for Volatility Clustering
# If squared returns are correlated, it means "large moves follow large moves".
# This confirms we need a GARCH model.
acf(abs(r), main="ACF |Returns|") # Absolute returns autocorrelation.
acf(r^2, main="ACF Returns^2")    # Squared returns autocorrelation.

dev.off()

par(mfrow=c(1,1)) # Reset plot window to single pane.

# --- Normality Test ---
# The Jarque-Bera test checks if returns follow a Normal (Bell Curve) distribution.
# H0 (Null Hypothesis): Data is Normal.
# We expect to REJECT this (p-value < 0.05) because financial data has "fat tails".
cat("\nJarque-Bera Test:\n")
print(jarque.bera.test(coredata(r)))

# ------------------------------------------------------------------------------
# 5. Stationarity Tests
# ------------------------------------------------------------------------------
# We check if the statistical properties (mean/variance) are constant over time.

# ADF Test on PRICE
# H0: Series has a unit root (Non-Stationary).
# We expect high p-value (Fail to reject H0), meaning Prices trend and are NOT stationary.
cat("\nADF Test (Price):\n")
print(summary(ur.df(x, type="drift", selectlags="AIC")))

# ADF Test on RETURNS
# We expect p-value < 0.01 (Reject H0), meaning Returns ARE stationary and safe to model.
cat("\nADF Test (Returns):\n")
print(adf.test(coredata(r)))

# ------------------------------------------------------------------------------
# 6. ARIMA Mean Model
# ------------------------------------------------------------------------------
# ARIMA models the "Mean" (average direction) of the returns.
# auto.arima() loops through combinations of p,d,q to find the best fit based on AIC score.

fit_arima <- auto.arima(r, seasonal = FALSE)
cat("\nARIMA Model:\n")
print(fit_arima) # Output shows the best (p,d,q) order, e.g., ARIMA(5,1,0).

# Check if the residuals (errors) look like white noise.
png("outputs/figures/arima_diagnostics.png",
    width = 1200, height = 900, res = 120)

checkresiduals(fit_arima)
dev.off()
# ------------------------------------------------------------------------------
# 7. GARCH Volatility Model
# ------------------------------------------------------------------------------
# While ARIMA models the Mean, GARCH models the Variance (Risk/Volatility).

# Extract the p (AR) and q (MA) orders from the optimal ARIMA model found above.
p <- fit_arima$arma[1]
q <- fit_arima$arma[2]

# Define the GARCH specification
spec <- ugarchspec(
  variance.model=list(model="sGARCH", garchOrder=c(1,1)), # Standard GARCH(1,1) is usually sufficient.
  mean.model=list(armaOrder=c(p,q), include.mean=TRUE),   # Use the ARIMA orders for the mean equation.
  distribution.model="std"  # Use "Student-t" distribution because data has fat tails (not normal).
)

# Fit the GARCH model to our return data 'r'
garch_fit <- ugarchfit(spec, data=r)

cat("\nGARCH Summary:\n")
show(garch_fit) # Look for "Robust Standard Errors" and significance of alpha/beta.

png("outputs/figures/garch_volatility.png",
    width = 1200, height = 700, res = 120)

plot(sigma(garch_fit),
     main = "Estimated GARCH Conditional Volatility",
     ylab = "Conditional volatility",
     xlab = "Time")

dev.off()
# ------------------------------------------------------------------------------
# 8. 1-Year Ahead Forecast (252 trading days)
# ------------------------------------------------------------------------------
# We forecast returns and volatility, then convert them back to Price levels.

n_ahead <- 252 # 1 trading year is ~252 days.

# Generate the forecast from the fitted GARCH model
garch_fc <- ugarchforecast(garch_fit, n.ahead=n_ahead)

# Extract predicted returns and predicted volatility (sigma)
ret_fc <- as.numeric(fitted(garch_fc))
sigma_fc <- as.numeric(sigma(garch_fc))

# Convert Log Returns back to Prices
# Formula: Future Price = Current Price * exp(cumulative sum of returns)
price0 <- as.numeric(last(x))  # Get the most recent actual price.
cumret <- cumsum(ret_fc)       # Sum up the predicted daily returns.

price_fc <- price0 * exp(cumret) # The central price forecast.

# Calculate 95% Confidence Intervals
# Upper = Forecast + 1.96 * Volatility
# Lower = Forecast - 1.96 * Volatility
upper <- price0 * exp(cumsum(ret_fc + 1.96*sigma_fc))
lower <- price0 * exp(cumsum(ret_fc - 1.96*sigma_fc))

# Create a future date sequence for plotting
fc_dates <- seq(
  from = index(x)[NROW(x)] + 1, # Start from the day after our data ends.
  by = 1,                       # Increment by 1 day.
  length.out = n_ahead          # Create 252 dates.
)

# Safety check to ensure dates match data length
stopifnot(length(fc_dates) == length(price_fc))

# Plot the Forecast
png("outputs/figures/price_forecast.png",
    width = 1200, height = 700, res = 120)

plot(fc_dates, price_fc, type="l",
     main="1-Year Price Forecast (GARCH)",
     xlab="Date", ylab="Forecast Price", ylim=range(lower, upper))

# Add confidence intervals as dashed lines
lines(fc_dates, upper, lty=2, col="green")
lines(fc_dates, lower, lty=2, col="red")

dev.off()

# ------------------------------------------------------------------------------
# 9. Extreme Value Theory (EVT) - GPD
# ------------------------------------------------------------------------------
# EVT focuses ONLY on the "tails" (extreme crashes), which normal models underestimate.
# We use the Peak-Over-Threshold (POT) method.

# 1. Get standardized residuals from GARCH (remove the volatility clustering).
# We negate (-) them because we are interested in Losses (left tail).
z <- -residuals(garch_fit, standardize = TRUE)
z <- z[is.finite(z)]

# 2. Define a Threshold (u)
# We choose the 95th percentile. We only model the worst 5% of losses.
u <- quantile(z, 0.95)
exceed <- z[z > u] # Filter only the data that exceeds this threshold.

# 3. Fit the Generalized Pareto Distribution (GPD) to these excesses.
gpd_fit <- fitgpd(z, threshold = u, est = "mle") # MLE = Maximum Likelihood Estimation.

cat("\nGPD Fit (POT Method):\n")
print(gpd_fit)

# 4. Calculate VaR and Expected Shortfall (ES)
N <- length(z)      # Total number of observations.
n <- length(exceed) # Number of observations in the tail.

# Extract Shape (xi) and Scale (beta) parameters from the fitted GPD model.
beta <- as.numeric(gpd_fit$par["scale"])
xi   <- as.numeric(gpd_fit$par["shape"]) # Shape determines how "fat" the tail is.

alpha <- 0.01 # We want the risk at the 1% level (1 in 100 day event).

# 5. Apply the closed-form GPD formulas for VaR and ES.
# Note: Includes a check for xi approx 0 (Exponential distribution case).
if (is.na(xi) || length(xi)==0 || abs(xi) < 1e-6) {
    # Special case: Shape parameter is zero (Light tail)
    VaR <- u + beta * log((N/n) * (1/alpha))
    ES  <- VaR + beta
} else {
    # Standard case: Heavy tail (Pareto)
    VaR <- u + (beta/xi) * (((N/n)*(1/alpha))^xi - 1)
    ES  <- VaR + (beta - xi*u) / (1 - xi)
}

# 6. Print Results
cat("\n1% Daily VaR:", round(VaR, 4), "\n") # Value at Risk: The loss threshold.
cat("1% Daily ES :", round(ES, 4), "\n")    # Expected Shortfall: Average loss if VaR is breached.

# ==============================================================================
# END OF SCRIPT
# ==============================================================================
