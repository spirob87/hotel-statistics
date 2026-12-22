# Hotel Survey Statistics

This project uses R to explore a survey of Greek hotels in 2023. It summarizes
hotel characteristics, examines differences in room rates across groups, and
models annual turnover using hotel size, room-rate, occupancy, and staffing
variables.

The conclusions below summarize the results recorded in the project analysis
and accompanying report. They are descriptive and exploratory; they should not
be interpreted as causal findings.

## License and academic attribution

The original R code and chart images created for this project by SPYRIDON BILIS
are licensed under the Apache License 2.0; see [LICENSE](LICENSE). This license does
not grant rights to the underlying survey data or to any third-party material.
The survey workbook is not included in this repository.

This project was prepared by SPYRIDON BILIS for the course “Quantitative
Methods” in the MSc “Economic Policies,” Department of Public Administration,
Panteion University, during the Winter Semester 2024–2025. The analysis data
was provided by Professor Georgios Petrakos
([Panteion University faculty profile](https://www.panteion.gr/faculty/petrakos-georgios/)).
This academic attribution does not mean that Panteion University or the
professor owns, licenses, or endorses the project.

## Project files

- `basic_hotel_statistics_english.r` Perform the statistic analysis.
- `UI.r` defines the Plumber endpoints, and `run_api.R` launches the API in a
  separate R process.
- The survey and Forbes sample datasets are not included. Provide an
  authorized workbook as input; the current scripts read Excel, not CSV.
- `delivery/` contains the project report, and `theory/` contains supplementary
  R analysis notes.
- `images/` contains selected chart-only figures extracted from the report and
  embedded below. The images show the plots without screenshots of surrounding
  report text.

## Run the API

The Plumber service defined in `UI.r` runs
`basic_hotel_statistics_english.r` on an uploaded XLSX workbook.

### Run locally

1. Install the required R packages within ther R.exe interpreter.
```r
install.packages(c(
  "plumber", "jsonlite", "zip", "xlsx", "DescTools", "car", "lmtest",
  "rootSolve", "R6"
))
```
2. The `xlsx` package also requires Java and a valid `JAVA_HOME`. The version of java for which the project worked is:

[OpenLogic OpenJDK 22.0.2+9 for Windows x64](https://builds.openlogic.com/downloadJDK/openlogic-openjdk/22.0.2+9/openlogic-openjdk-22.0.2+9-windows-x64.zip)

Download it and install it using proper JAVA_HOME and PATH configuration



In a separate PowerShell or Command Prompt opened in the project directory,
run:

```powershell
Rscript.exe .\run_api.R
```

Do not start the API with RGui's **Source** or **Run** commands; the server
blocks its R process while running. Keep the terminal open and press `Ctrl+C`
to stop the server. It listens on `http://127.0.0.1:8080` by default. Set
`PORT` or `PLUMBER_HOST` to change the port or bind address.

### Run with Docker Compose

Docker Desktop with Linux containers is required. From the project directory:

```powershell
docker compose up --build
```

The Dockerfile builds on the official `r-base:4.6.2` image, installs Java and
the system libraries required by the R packages, configures `rJava`, and
installs the API's R packages into the image. The first build can take several
minutes. The project directory is mounted into the container, so R source
changes do not require rebuilding the image. Rebuild with `docker compose up
--build` after changing the Dockerfile or its package list. Stop the service
with `Ctrl+C`, or run `docker compose down` to remove the container.

The bundled JDK supports the `xlsx` package's Java-based Excel import.

Compose publishes the API on `http://127.0.0.1:8080`. If that host port is
already in use, set a different one before starting:

```powershell
$env:API_PORT = "8081"
docker compose up
```

Then use `http://127.0.0.1:8081` instead.

## REST API reference

### Endpoints

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/health` | Check API availability. |
| `POST` | `/analyze` | Analyze an uploaded XLSX workbook and return a ZIP archive. |

Open the interactive Plumber/Swagger documentation at
`http://127.0.0.1:8080/__docs__/#/default` while the API is running. Use the
selected host port instead if you changed `API_PORT`.

### Analyze request

Upload an XLSX workbook up to 50 MiB. Swagger uses the `xlsx` field in a
`multipart/form-data` request; scripts may also send the raw XLSX bytes as the
request body.

| Query parameter | Default | Description |
| --- | --- | --- |
| `a` | `1.00001` | Analysis parameter. |
| `num_of_buckets` | `10` | Number of buckets. |
| `num_rows` | `2` | Number of plot rows per figure. |
| `num_cols` | `3` | Number of plot columns per figure. |
| `nas_limit` | `10` | Minimum number of missing values required before replacing a column. |
| `colClasses` | ["numeric", "character", "character", "numeric", "numeric", "character", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric"] | URL-encoded JSON array with one R type per first-worksheet column. Supported types: `numeric`, `character`, `integer`, `logical`, `Date`, and `POSIXct`. The API validates its length against the worksheet. |
| `factor_columns` | ["STARS", "REGION", "OPERATION", "CHAIN", "HOTELEMPLOYEES01", "BOOKINGOTA"] | URL-encoded JSON array of first-worksheet column names to convert to factors. Use `factor_columns=%5B%5D` to convert none. |

### Response

The response downloads as `analysis-results.zip`. It contains `analysis.txt`
with captured command-line output, a `plots/` directory with generated PNGs,
and `analysis-report.html` with the text and figures in analysis order. The
server terminal also logs the analysis text with a timestamp on each line;
timestamps are not added to `analysis.txt`.

### Example upload

This PowerShell example uses the default query parameters:

```powershell
curl.exe -X POST `
  "http://127.0.0.1:8080/analyze" `
  -H "accept: application/octet-stream" `
  -F "xlsx=@Hotel_Data_Survey_2023.xlsx;type=application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
```

```powershell
curl -X 'POST' \
  'http://127.0.0.1:8080/analyze?a=1.00001&num_of_buckets=10&nas_limit=10&colClasses=%5B%22numeric%22%2C%20%22character%22%2C%20%22character%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22character%22%2C%20%09%22character%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%09%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22character%22%2C%20%22numeric%22%2C%20%09%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%2C%20%22numeric%22%5D&factor_columns=%5B%22STARS%22%2C%20%22REGION%22%2C%20%22OPERATION%22%2C%20%22CHAIN%22%2C%20%22HOTELEMPLOYEES01%22%2C%20%22BOOKINGOTA%22%5D&num_rows=2&num_cols=3' \
  -H 'accept: application/octet-stream' \
  -H 'Content-Type: multipart/form-data' \
  -F 'xlsx=@Hotel_Data_Survey_2023.xlsx;type=application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
```

## What the analysis does

The dataset used for the reported analysis contained 744 observations and 23
columns. The analysis added a derived region-group column, resulting in 24
columns. The workflow is:

1. **Import and inspect the data.** The script reads the first worksheet of a
   selected `.xlsx` workbook, converts selected categorical columns to factors,
   and prints the structure, summaries, and unique values.
2. **Explore hotel characteristics.** It calculates descriptive statistics
   for numeric variables and opens plots for numeric distributions.
3. **Prepare analysis variables.** It groups regions into mainland and island
   categories, adjusts non-missing `TURNOVER2023` values below 1,000 by
   multiplying them by 1,000, and fills missing values in selected numeric
   columns using medians grouped by hotel star rating.
4. **Compare regional proportions.** It calculates confidence intervals for
   the mainland and island shares.
5. **Model turnover.** It uses stepwise selection for an initial linear model,
   checks diagnostics, and evaluates candidate models with log transformations.
6. **Compare May double-room rates (`ARR0523`).** It compares rates by
   operation type and hotel star rating using plots, tests, and diagnostics.

## Reusable function manual

The shared helpers are defined in `common_statistics.r` and sourced by the
English analysis script. To call them from an R session, set the working
directory to the project root and source the file:

```r
source("common_statistics.r")
```

The functions use base R plus `DescTools` for descriptive measures and
binomial intervals, `car` for VIF, and `lmtest` for the Durbin-Watson test.
The interactive workbook picker and settings dialog are defined in `UI.r`;
they additionally need `tcltk` and an interactive desktop. When calling the
shared helpers directly, load the packages used by the functions you need:

```r
library(DescTools) # descriptive statistics and confidence intervals
library(car)       # variance inflation factors
library(lmtest)    # Durbin-Watson test
```

### Input and data inspection

- **Interactive workbook picker (`UI.r`)** — The read-only workbook path has a
  **Browse...** button that opens a parented file picker. It repeats until an
  `.xlsx` file is selected, changes the working directory to that workbook's
  folder, and returns the selected path. API or other non-interactive callers
  should pass the workbook path directly instead.
- **`convert_columns_to_factors(data, factor_columns)`** — Returns a copy of
  `data` with the named columns converted to factors. `data` is the imported
  data frame and `factor_columns` is a character vector of categorical column
  names. It stops with a clear error if any requested name is absent. Convert
  categories before summaries and regression so R does not treat category
  labels as continuous measurements.
- **`print_all_statistics(data)`** — Prints the data structure, first rows,
  whole-frame summary, per-column summaries, and unique values. Pass the data
  frame to inspect after import or preparation; this is a broad diagnostic
  checkpoint, not a returned statistics object.
- **`print_all_summaries_per_column(dataframe)`** — Prints base R
  `summary()` output for each column. Use when you want a quick per-variable
  scan without the additional structure and unique-value output.
- **`print_all_unique_values_per_column(dataframe)`** — Prints the distinct
  values in every column. Use it to validate category spelling, factor levels,
  or unexpected codes.
- **`print_variable_unique_values_and_summary(variable, variable_name)`** —
  Prints unique values and a summary for one vector. `variable` is the column
  or vector to inspect; `variable_name` is the display label. Use this after
  creating a derived field or changing a particular measure.
- **`delete_rds_files()`** — Removes every `.rds` file in the current working
  directory and invisibly returns the paths it attempted to remove. This
  helper is not called automatically by the analysis. It is destructive; run
  it only in a dedicated directory containing disposable RDS files.

### Descriptive statistics and plots

- **`calculate_all_basic_stats(data)`** — Returns a named list of statistics
  for numeric/integer columns: mean, five-number summary, sample and population
  standard deviations, sample and population coefficients of variation,
  mean/median absolute deviations, skewness, kurtosis, Gini coefficient, and
  geometric mean. Missing observations are omitted per measure. The population
  standard deviation treats the non-missing values as the full population.
  Geometric means and Gini coefficients require non-negative values; negative
  values do not have a meaningful geometric mean.
- **`print_statistics_for_all_columns(all_stats, column_names)`** — Prints
  available descriptive measures from the result of
  `calculate_all_basic_stats()`. `column_names` selects what to display;
  non-numeric columns are skipped because they have no numeric statistics.
- **`do_specific_plot_for_every_column(data, column_names, plot_type,
  all_stats, num_of_buckets, num_figs_row, num_figs_col,
  new_plot_device = grDevices::dev.new)`** — Draws one plot type for selected
  numeric columns, arranging them in a grid and opening a new device as needed.
  `plot_type` is `"boxplot"` or `"hist_density"`; histogram plots use
  `all_stats` for their range. Supply `new_plot_device` when plots must be
  captured to files rather than opened in interactive windows.
- **`useful_plots(data, all_stats, num_of_buckets, num_figs_row,
  num_figs_col, new_plot_device = grDevices::dev.new)`** — Calls the plotting
  helper twice to create both boxplots and histogram-density plots for the
  numeric columns in `data`. `all_stats` should be from
  `calculate_all_basic_stats()`.
- **`print_all_detailed_stats(data, num_of_buckets, num_rows, num_cols,
  open_plot = grDevices::dev.new)`** — Convenience workflow: calculates the
  statistics, prints them, plots numeric distributions, and returns the
  statistics list. Use `open_plot` to integrate with an API or report renderer
  that supplies its own graphics device. There is no separate `all_stats`
  input because this function computes it.

### Proportions and missing-value preparation

- **`calculate_cis_binom(data, column_name, conf_level = 0.95,
  method_to_use = c("wald", "wilson", "agresti-coull", "jeffreys",
  "pratt"))`** — Returns a named list of binomial confidence intervals, one
  for each observed category in `data[[column_name]]`. Missing categories are
  omitted from the denominator. Set `conf_level` to the desired confidence
  level and `method_to_use` to one or more methods supported by
  `DescTools::BinomCI()`. This is used to report uncertainty around region
  shares rather than only point percentages.
- **`calculate_group_medians(dataframe, independent_column,
  dependent_column)`** — Calculates one median per non-missing group and
  returns them in a named list. `independent_column` is the numeric measurement
  and `dependent_column` defines the groups, for example turnover grouped by
  hotel stars. Missing measurement values are ignored.
- **`replace_missing_values_with_group_medians(dataframe,
  independent_column, dependent_column, group_medians)`** — Returns the
  measurement vector with missing values filled from matching group medians.
  Pass the same columns and the list returned by `calculate_group_medians()`.
  Existing values are unchanged; missing group labels or groups without a
  usable median remain missing. Group-specific imputation preserves group
  differences better than one overall median.
- **`replace_column_value_with_median(DATA2, columns,
  specific_column_name)`** — Returns a copied data frame with missing values
  filled for selected numeric columns, using medians within
  `specific_column_name` groups. `columns` can be column names or integer
  positions. Non-numeric columns and values in rows without a group are left
  unchanged. Use this when several sparse numeric fields need the same
  grouping rule.
- **`replace_zero_or_negative_values_with(DATA2_filtered, dependent_var,
  significant_vars, replacement_value, apply_log_on_dependent = TRUE,
  apply_log_on_significant_vars = rep(FALSE,
  length(significant_vars)))`** — Returns a copy of the data frame with
  non-positive values replaced only in the response/predictors selected for
  logarithmic transformation. The logical vector
  `apply_log_on_significant_vars` must be a logical vector or a list of scalar
  logicals aligned position-by-position with `significant_vars`; the response
  is controlled separately by `apply_log_on_dependent`. The positive finite
  `replacement_value` must not
  already occur in a column being changed. This makes `log()` computable, but
  replacement changes the data and model interpretation, so choose the value
  deliberately.

Example group-median workflow:

```r
medians_by_stars <- calculate_group_medians(
  DATA2, "TURNOVER2023", "STARS"
)
DATA2$TURNOVER2023 <- replace_missing_values_with_group_medians(
  DATA2, "TURNOVER2023", "STARS", medians_by_stars
)
```

Example model-and-diagnostics workflow:

```r
fit <- myLM(DATA2, "TURNOVER2023")
dar_watson_test(
  fit$forward_model,
  fit$backward_model,
  fit$reduced_model,
  open_plot = grDevices::dev.new
)
regression_without_multicollinearity(fit$reduced_model)
```

### Regression and diagnostics

- **`myLM(DATA2, variable_name, significance_level = 0.05)`** — Fits the full
  model, a null/intercept-only model, forward and backward stepwise models,
  and a reduced model containing predictors whose backward-model p-values are
  at or below `significance_level`. `DATA2` must contain a numeric response
  named by `variable_name`. The returned named list includes the filtered
  data, all fitted models, and `significant_vars`; use these named elements
  rather than relying on list positions. Stepwise selection uses AIC; the
  p-value threshold is a separate rule for constructing the reduced model.
- **`dar_watson_test(forward_model, backward_model, reduced_model,
  open_plot)`** — Opens a diagnostic graphics device and plots each model's
  standard `lm` diagnostic panels, then prints `lmtest::dwtest()` for the
  reduced model. `open_plot` is a function that opens a device. These checks
  help identify residual-pattern and autocorrelation concerns; they do not
  establish that model assumptions are satisfied.
- **`regression_without_multicollinearity(reduced_model)`** — Prints
  `car::vif()` for the reduced `lm` model. VIFs describe predictor
  collinearity and should be interpreted as diagnostics, not as a definitive
  pass/fail decision.

## Reported findings

### Descriptive overview

The report describes strong seasonality: August has the highest reported room
prices and occupancy, and employee counts are higher in August. Foreign
tourists account for most visitors. Hotel size, turnover, and employment-cost
variables are strongly right-skewed, with some unusually large observations.
These are descriptive patterns in the surveyed data.

#### Hotel distributions and outliers

The following plots are from the report's `DATA2` distribution section
(report pages 106–108). They illustrate the long right tails and outliers
visible in hotel size, room rates, turnover, occupancy, staffing, and
employment-cost variables. The `aa` panel is a row identifier, not a hotel
measure.

![DATA2 boxplots for rooms, beds, months, and May/August room rates](images/hotel-data2-boxplots-rooms-and-seasonality.jpg)

*Source: report page 106. The room and bed plots show a broad range of hotel
sizes; the May and August room-rate plots include high-value outliers.*

![DATA2 boxplots for room rates, occupancy, turnover, and foreign guest share](images/hotel-data2-boxplots-rates-turnover.jpg)

*Source: report page 107. The turnover and room-rate variables have extreme
upper observations; the occupancy and foreign-guest-share scales differ from
the monetary variables.*

![DATA2 boxplots for booking share, staffing, and employment costs](images/hotel-data2-boxplots-staff-and-costs.jpg)

*Source: report page 107. Employee counts and employment costs have many
high-end observations relative to their central ranges.*

![DATA2 histograms for room rates, occupancy, turnover, and foreign guest share](images/hotel-data2-histograms-rates-turnover.jpg)

*Source: report page 108. In particular, the turnover histogram concentrates
most observations near the lower end and has a long right tail, consistent
with the report's description of strong skewness.*

### Mainland and island hotel shares

The following Wilson confidence intervals are calculated from the 744 hotels.
The share estimates correspond to 387 mainland and 357 island hotels.

| Region group | Hotels |  Share | 95% Wilson confidence interval |
| ------------ | -----: | -----: | -----------------------------: |
| Mainland     |    387 | 52.02% |                 48.43%–55.59% |
| Island       |    357 | 47.98% |                 44.41%–51.57% |

These intervals describe each group proportion. Their overlap is not, by
itself, a formal test of whether the two proportions differ.

### Turnover regression

The initial reduced model uses `ROOMS`, `ARR1023`, `OR1023`, and
`EMPLOYEES0823` to predict `TURNOVER2023`. Its adjusted R-squared is 0.3542.
The reported log-response model has a higher adjusted R-squared (0.6095):

```text
log(TURNOVER2023) ~ log(ROOMS) + ARR1023 + OR1023 + log(EMPLOYEES0823)
```

In R, `log()` is the natural logarithm; despite the script's label
“log10”, this model does not use base-10 logarithms.

| Term                   | Estimate |  p-value |
| ---------------------- | -------: | -------: |
| Intercept              |   8.6282 |  < 2e-16 |
| `log(ROOMS)`         |   0.5592 |  < 2e-16 |
| `ARR1023`            |  0.00656 | 2.00e-13 |
| `OR1023`             |  0.00927 | 1.51e-06 |
| `log(EMPLOYEES0823)` |   0.4872 |  < 2e-16 |

The model was fitted to 744 observations. The recorded Durbin–Watson result is
1.9668 (p = 0.3233), and the reported variance inflation factors range from
about 1.28 to 2.93. The report also notes non-normality and heteroskedasticity
in diagnostics of the original-scale model.

The log-response model is a reported candidate, not proof that the model is
fully validated. The script compares models with different transformations of
the response; AIC/BIC values and nested-model ANOVA comparisons across
different response scales should not be treated as directly comparable model
selection evidence.

#### Log-response model diagnostics

The report's diagnostic panel for the selected log-response candidate is
reproduced below (report page 151). It helps assess residual shape, changing
variance, and influential observations; visible departures in the Q-Q plot
and leverage panel support treating the model as exploratory.

![Diagnostic plots for the reported log-response turnover model](images/turnover-log-model-diagnostics.jpg)

### May double-room rates by operation type

The recorded group means are 86.23 for seasonal hotels and 81.10 for
year-round hotels. The test results do not provide clear evidence of a
difference in May rates:

| Test or check                         | Result                                                            |
| ------------------------------------- | ----------------------------------------------------------------- |
| Wilcoxon rank-sum test                | p = 0.7661                                                        |
| Welch two-sample t-test               | p = 0.2647; 95% CI for seasonal minus year-round: −3.89 to 14.14 |
| Shapiro–Wilk test on ANOVA residuals | W = 0.7288, p < 2.2e-16                                           |
| Levene test for equal variances       | p = 0.0220                                                        |

The normality and equal-variance checks indicate that the ANOVA assumptions
are not met. The Wilcoxon and Welch results are included as reported, but
should be interpreted with those diagnostics in mind.

The boxplot below compares May room rates by operation type (report page 154).
The group centers are similar, while both groups contain high-rate outliers.
The accompanying residual plots (report page 155) show the right-skewed
residual distribution and its departure from a straight normal Q-Q pattern.

![May double-room price by seasonal or year-round operation](images/may-room-price-operation-boxplot.jpg)

![Histogram and Q-Q plot of residuals for the operation-type comparison](images/may-room-price-operation-residual-checks.jpg)

### May double-room rates by hotel star rating

The analysis reports differences in the Tukey-adjusted pairwise comparisons
for most star-rating groups. The two comparisons not significant at the 0.05
level are:

| Star-rating comparison | Tukey-adjusted p-value | Reported at 0.05 level             |
| ---------------------- | ---------------------: | ---------------------------------- |
| 2 stars vs. 1 star     |                 0.9981 | Not significant                    |
| 3 stars vs. 1 star     |                 0.0752 | Not significant                    |
| All other pairs        |                 < 0.01 | Significant in the reported output |

However, the residual normality test (W = 0.7154, p < 2.2e-16) and Levene
test (p = 6.239e-16) both indicate that the assumptions for the standard
ANOVA/Tukey procedure are violated. Treat these pairwise results as
exploratory rather than definitive; a variance-robust omnibus test and
appropriate post-hoc comparisons would be preferable for stronger inference.

The star-rating boxplot (report page 159) shows higher central May room rates
for higher star categories, alongside outliers and unequal spreads. The
residual plots (page 160) illustrate the non-normality. The Tukey comparison
plot (page 163) shows which pairwise confidence intervals cross zero: the
2-versus-1 and 3-versus-1 intervals include zero, matching the two
non-significant adjusted p-values in the table.

![May double-room price by hotel star rating](images/may-room-price-star-boxplot.jpg)

![Histogram and Q-Q plot of residuals for the star-rating comparison](images/may-room-price-star-residual-checks.jpg)

![Tukey-adjusted pairwise mean differences in May room price by star rating](images/may-room-price-star-tukey-comparisons.jpg)

## Requirements

- For local interactive runs: Windows, because the analysis script uses a
  Windows-oriented Java setup, a graphical file picker, and interactive
  plotting windows. The Docker Compose API path runs in a Linux container and
  does not use the file picker or interactive plot windows.
- R for local runs. The script header records R 4.2.0 as the version used
  during development.
- The R packages `rootSolve`, `xlsx`, `DescTools`, `car`, `lmtest`, and `R6`;
  the scripts attempt to install missing packages. They also use `tcltk` for
  the file picker. Excel import through `xlsx` requires a working Java
  installation.
- An `.xlsx` workbook whose first worksheet follows the expected 23-column
  layout. The original survey workbook is not distributed with this project;
  use an input file you are authorized to process.

On startup, the scripts attempt to download and configure OpenLogic OpenJDK
22.0.2+9. The downloaded archive and expected extracted directory use the
release name `openlogic-openjdk-22.0.2+9-windows-x64`. If the download,
extraction, or `rJava` setup fails, configure a compatible Java installation
for R before running the analysis.

## Security notes for OpenLogic OpenJDK 22.0.2+9

The archive referenced above is [OpenLogic OpenJDK 22.0.2+9 for Windows x64](https://builds.openlogic.com/downloadJDK/openlogic-openjdk/22.0.2+9/openlogic-openjdk-22.0.2+9-windows-x64.zip).
Java 22 is a non-LTS release, and 22.0.2 is no longer on the current upstream
security-update line. Do not treat this build as a currently maintained
runtime.

The CVEs below are listed in the OpenJDK advisories for fixes included by
22.0.2. They are **not claims that these CVEs remain unfixed in 22.0.2**. This
is not a complete assessment of vulnerabilities that may affect the exact
OpenLogic archive; verify vendor backports and later advisories before making
security claims about the artifact.

| CVE                                                              | Advisory and details                                                                          | Status in 22.0.2                                        |
| ---------------------------------------------------------------- | --------------------------------------------------------------------------------------------- | ------------------------------------------------------- |
| [CVE-2024-21094](https://nvd.nist.gov/vuln/detail/CVE-2024-21094) | [OpenJDK advisory, 2024-04-16](https://openjdk.org/groups/vulnerability/advisories/2024-04-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21085](https://nvd.nist.gov/vuln/detail/CVE-2024-21085) | [OpenJDK advisory, 2024-04-16](https://openjdk.org/groups/vulnerability/advisories/2024-04-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21011](https://nvd.nist.gov/vuln/detail/CVE-2024-21011) | [OpenJDK advisory, 2024-04-16](https://openjdk.org/groups/vulnerability/advisories/2024-04-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21068](https://nvd.nist.gov/vuln/detail/CVE-2024-21068) | [OpenJDK advisory, 2024-04-16](https://openjdk.org/groups/vulnerability/advisories/2024-04-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21012](https://nvd.nist.gov/vuln/detail/CVE-2024-21012) | [OpenJDK advisory, 2024-04-16](https://openjdk.org/groups/vulnerability/advisories/2024-04-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21147](https://nvd.nist.gov/vuln/detail/CVE-2024-21147) | [OpenJDK advisory, 2024-07-16](https://openjdk.org/groups/vulnerability/advisories/2024-07-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21145](https://nvd.nist.gov/vuln/detail/CVE-2024-21145) | [OpenJDK advisory, 2024-07-16](https://openjdk.org/groups/vulnerability/advisories/2024-07-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21140](https://nvd.nist.gov/vuln/detail/CVE-2024-21140) | [OpenJDK advisory, 2024-07-16](https://openjdk.org/groups/vulnerability/advisories/2024-07-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21144](https://nvd.nist.gov/vuln/detail/CVE-2024-21144) | [OpenJDK advisory, 2024-07-16](https://openjdk.org/groups/vulnerability/advisories/2024-07-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21131](https://nvd.nist.gov/vuln/detail/CVE-2024-21131) | [OpenJDK advisory, 2024-07-16](https://openjdk.org/groups/vulnerability/advisories/2024-07-16) | Listed among fixes in the advisory; included by 22.0.2. |
| [CVE-2024-21138](https://nvd.nist.gov/vuln/detail/CVE-2024-21138) | [OpenJDK advisory, 2024-07-16](https://openjdk.org/groups/vulnerability/advisories/2024-07-16) | Listed among fixes in the advisory; included by 22.0.2. |

## Run the analysis

1. Install R and, optionally, RStudio.
2. Open `basic_hotel_statistics_english.r` in RStudio and run the script, or source
   it from the R console. For example, from the project directory:

   ```r
   setwd("C:\\opt\\Ideaprojects\\metaptixiako-oikonomika")
   source("basic_hotel_statistics_english.r")
   ```

   To run the Greek-language version instead:

   ```r
   setwd("C:\\opt\\Ideaprojects\\metaptixiako-oikonomika")
   source("basic_statistics.r")
   ```
3. Copy your authorized `.xlsx` input into a dedicated scratch folder outside
   the project, such as `C:\Users\<your-user>\data-analysis-run\`.
4. When the file-selection dialog opens, select the workbook copy in that
   scratch folder.
5. Keep R running while the script processes the data and displays plots. The
   script changes its working directory to the folder containing the selected
   workbook.
6. In an interactive run, find the generated files in that workbook folder:

   - `output.txt` contains the printed analysis results.
   - `DATA1.rds` contains the imported data after selected columns are
     converted to factors.
   - `DATA2.rds` contains the data after the region grouping, turnover
     adjustment, and imputation steps.

## Important file behavior

Interactive runs show a required-fields dialog with a read-only workbook path
and **Browse...** button, followed by fields for comma-separated column
classes and factor-column names. The file picker blocks its parent dialog and
changes the working directory to the selected workbook's folder. The analysis
writes `DATA1.rds`, `DATA2.rds`, and `output.txt` there,
overwriting files with those names if they already exist. It does **not**
automatically delete other `.rds` files; `delete_rds_files()` is a separate,
manual helper. For API runs, the script writes the RDS backups in the
executing user's home directory; the service copies them into the response
archive and removes its temporary request files afterward.

For a safer interactive run, copy the workbook into a dedicated scratch folder
and select that copy. The file picker retries if it is cancelled or given an
invalid file; stop execution from RStudio if you need to abort.

## TODO

- Verify the OpenLogic OpenJDK 22.0.2+9 download and `rJava` setup on a clean
  Windows installation.
- Reassess the model comparisons so candidate models use comparable response
  scales and selection criteria.
- Use variance-robust methods for the May-rate comparisons and report
  assumption checks alongside inferential conclusions.
- Find another version of java with less vurnerabilities
