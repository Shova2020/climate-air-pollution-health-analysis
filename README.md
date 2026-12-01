# Climate Change, Air Pollution and Human Health: A Global Statistical Study

An exploratory statistical analysis in **R** of how temperature and air pollution (PM2.5) changed worldwide between 1990 and 2020, and how these changes relate to changes in life expectancy.

## Research Questions

1. How have global temperature anomalies and PM2.5 exposure changed over the last 30 years?
2. Is the change in PM2.5 exposure associated with the change in life expectancy across countries?
3. Does this association hold after controlling for temperature change and CO2 emissions per capita?

## Data Sources

| Dataset | Source |
|---|---|
| Annual temperature anomalies | Our World in Data |
| PM2.5 air pollution exposure | Our World in Data |
| CO2 emissions per capita | World Bank |
| Life expectancy at birth | World Bank |

## Methods

- Data cleaning and merging with `tidyverse` (country and country code joins)
- Change variables computed for 1990 to 2020 (PM2.5, life expectancy, CO2 per capita; temperature as 5-year averages, 1988-1992 vs 2016-2020)
- Trend analysis with linear regression and `ggplot2`
- Spearman rank correlation (`cor.test`), chosen because the variables are not normally distributed
- Multiple linear regression with diagnostic plots
- Sensitivity check: model re-run after removing two outlier countries (South Sudan, United Kingdom)

## Key Findings

- **Temperature:** the average temperature anomaly across countries rose by about **0.33 °C per decade** from 1990 to 2020 (R² = 0.82, p < 0.001).
- **PM2.5 and life expectancy:** a weak but statistically significant positive correlation between the change in PM2.5 and the change in life expectancy (Spearman rho = 0.147, p = 0.038).
- **Regression:** after adding temperature and CO2 changes, `pm25_change` stays significant (coefficient = 0.10, p = 0.023), but the model explains only about 5% of the variation (adjusted R² = 0.048).
- **Robustness:** removing the two outliers gives almost the same result for `pm25_change` (p = 0.027).

## Interpretation and Limitations

- The positive PM2.5 coefficient does **not** mean pollution increases life expectancy. Countries that developed quickly saw both rising pollution and rising life expectancy; income, healthcare and industrialization are confounders not included in the model.
- The analysis is at country level and shows association, not causation.
- The temperature trend is a simple average across countries and does not weight by country size or population, so it is not the true global mean temperature.
- About 25 countries were dropped from the regression because of missing data.
- South Sudan shows an unusually large life expectancy increase (29 years), which may reflect data quality issues.

## Repository Structure

```
├── climate_data.R        # full analysis script
├── plot1_temp_trend.png
├── plot2_pm25_trend.png
├── plot3_temp_vs_pm25.png
└── README.md
```

## How to Run

1. Download the datasets listed above into one folder.
2. Open `climate_data.R` in RStudio and set the working directory to that folder.
3. Install the required package: `install.packages("tidyverse")`
4. Run the script step by step.

## Tools

R 4.6.1, RStudio, tidyverse (dplyr, tidyr, ggplot2)

## Author

Samia Selim Sova, Statistics student, Kushtia Government College, Bangladesh
