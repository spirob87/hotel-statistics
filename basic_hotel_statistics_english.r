# R version used by this program: version 4.2.0 (2022-04-22 ucrt)

# Load the shared function library before changing the working directory.
script_arg = grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
if (length(script_arg) == 1) {
	script_path = sub("^--file=", "", script_arg)
} else {
	source_paths = vapply(sys.frames(), function(frame) {
		if (is.null(frame$ofile)) "" else frame$ofile
	}, character(1))
	source_paths = source_paths[nzchar(source_paths)]
	if (length(source_paths) > 0) {
		script_path = tail(source_paths, 1)
	} else {
		script_path = file.path(getwd(), "basic_statistics.r")
	}
}
script_dir = dirname(normalizePath(script_path))
source(file.path(script_dir, "common_statistics.r"), local = environment())

# Disable all warnings (mainly because they occur during library imports)
options(warn = -1)

# Retrieve JAVA_HOME from the environment variables to check
# whether it is already set. If it is, do not set it again. If it is not,
# it must be set.
JAVA_PATH_DEF = Sys.getenv("JAVA_HOME")
if (.Platform$OS.type == "windows") {
	print(JAVA_PATH_DEF)

	setwd(path.expand("~"))

	if (!file.exists(paste(getwd(),"\\openjdk.zip", sep = ""))) {
		options(timeout = 600)
		print(paste(getwd(),"\\openjdk.zip", sep = ""))
		download.file("https://builds.openlogic.com/downloadJDK/openlogic-openjdk/22.0.2+9/openlogic-openjdk-22.0.2+9-windows-x64.zip", destfile = paste(getwd(),"\\openjdk.zip", sep = ""))
	}

	if (!file.exists(paste(getwd(),"\\Java_", Sys.getenv("USERNAME"), sep = ""))) {
		dir.create(paste(getwd(),"\\Java_", Sys.getenv("USERNAME"), sep = ""), recursive = TRUE)
		unzip(paste(getwd(),"\\openjdk.zip", sep = ""), exdir = paste(getwd(),"\\Java_", Sys.getenv("USERNAME"), sep = ""))
	}

	JAVA_PATH_DEF = paste(getwd(),"\\Java_", Sys.getenv("USERNAME"),"\\openlogic-openjdk-22.0.2+9-windows-x64", sep = "")
	Sys.setenv(JAVA_HOME = JAVA_PATH_DEF)

	path_pc = Sys.getenv("PATH")
	print(path_pc)
	if (!grepl(JAVA_PATH_DEF, path_pc, fixed = TRUE)) {
		Sys.setenv(PATH = paste(
			path_pc, file.path(JAVA_PATH_DEF, "bin"),
			sep = .Platform$path.sep
		))
	}
} else if (!nzchar(JAVA_PATH_DEF)) {
	java_path = Sys.which("java")
	if (!nzchar(java_path)) {
		stop("Java must be installed and available on PATH.", call. = FALSE)
	}
	JAVA_PATH_DEF = dirname(dirname(normalizePath(java_path)))
	Sys.setenv(JAVA_HOME = JAVA_PATH_DEF)
}

setwd(path.expand("~"))

# Install packages only if they are not already installed
if (!requireNamespace("rootSolve", quietly = TRUE)) {
    install.packages("rootSolve", repos = "https://cloud.r-project.org")
}
if (!requireNamespace("xlsx", quietly = TRUE)) {
    install.packages("xlsx", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("DescTools", quietly = TRUE)) {
    install.packages("DescTools", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("car", quietly = TRUE)) {
    install.packages("car", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("lmtest", quietly = TRUE)) {
    install.packages("lmtest", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("R6", quietly = TRUE)) {
    install.packages("R6", repos = "https://cran.rstudio.com/")
}

# Load the xlsx and DescTools libraries
library(xlsx)
library(DescTools)
# For checking multicollinearity in the regression model
library(car)
# Residual independence
library(lmtest)
# Use classes
library(R6)

default_col_classes = c(
	"numeric", "character", "character", "numeric", "numeric", "character",
	"character", "numeric", "numeric", "numeric", "numeric", "numeric",
	"numeric", "numeric", "numeric", "numeric", "character", "numeric",
	"numeric", "numeric", "numeric", "numeric", "numeric"
)
default_factor_columns = c(
	"STARS", "REGION", "OPERATION", "CHAIN", "HOTELEMPLOYEES01", "BOOKINGOTA"
)
if (!exists("analysis_config", inherits = FALSE)) {
	analysis_config = list(
		a = 1.00001,
		num_of_buckets = 10,
		colClasses = default_col_classes,
		factor_columns = default_factor_columns,
		num_rows = 2,
		num_cols = 3,
		split_output = TRUE
	)
}
a = analysis_config$a
num_of_buckets = analysis_config$num_of_buckets
colClasses = analysis_config$colClasses
factor_columns = analysis_config$factor_columns
num_rows = analysis_config$num_rows
num_cols = analysis_config$num_cols
open_plot = if (is.function(analysis_config$open_plot)) analysis_config$open_plot else grDevices::dev.new

print(a)
print(num_of_buckets)
print(colClasses)
print(num_rows)
print(num_cols)

xlsx_path = analysis_config$xlsx_path
if (is.null(xlsx_path)) {
	if (!interactive()) {
		stop("analysis_config$xlsx_path is required for non-interactive execution.", call. = FALSE)
	}
	library(tcltk)
	xlsx_path = read_input()
}
DATA1 = read.xlsx(xlsx_path, sheetIndex = 1, colClasses = colClasses)
if (ncol(DATA1) != length(colClasses)) {
	stop(sprintf(
		"colClasses has %d entries, but the first Excel worksheet has %d columns.",
		length(colClasses),
		ncol(DATA1)
	), call. = FALSE)
}
output_path = analysis_config$output_path
if (is.null(output_path)) output_path = file.path(getwd(), "output.txt")
sink(output_path, split = isTRUE(analysis_config$split_output))
DATA1 = convert_columns_to_factors(DATA1, factor_columns)

print("The file was imported successfully")

print("Question 1a")
# Question 1a

print_all_statistics(DATA1)

# Save datafrane in an RDS file for backup
saveRDS(DATA1, "DATA1.rds")

# Create a deep copy of DATA1 in DATA2
DATA2 = readRDS("DATA1.rds")

all_stats = print_all_detailed_stats(DATA2, num_of_buckets, num_rows, num_cols, open_plot)




	# UP TO HERE



print("Question 1b")
# Question 1b
# Create a new factor: if REGION indicates mainland Greece,
# return "MAINLAND"; otherwise return "ISLAND".
DATA2$REGION_TWO = as.factor(ifelse(DATA2$REGION %in% c("ATTIKI", "CENTRAL MACEDONIA", "PELOPONNESE", "EAST MACEDONIA THRACE", "THESSALY", "WEST GREECE", "IPEIROS", "CENTRAL GREECE", "WEST MACEDONIA"), "ΗΠΕΙΡΩΤΙΚΗ", "ΝΗΣΙΩΤΙΚΗ"))
str(DATA2)

print_variable_unique_values_and_summary(DATA2$REGION_TWO, 'REGION_TWO')


print("Question 1c")
# Question 1c
# Find the median of TURNOVER2023 for each group
# where the star rating is 1, 2, 3, 4, or 5.
# There are five medians in total, one for each
# TURNOVER2023 group with the corresponding star rating.
median_turnover_by_stars = calculate_group_medians(DATA2, "TURNOVER2023", "STARS")

# If annual turnover is less than 1000 and not NA, multiply the corresponding TURNOVER2023 value by 1000.
DATA2$TURNOVER2023 = ifelse(DATA2$TURNOVER2023 < 1000 & !is.na(DATA2$TURNOVER2023), DATA2$TURNOVER2023 * 1000, DATA2$TURNOVER2023)
# For each group of NA values in TURNOVER2023 where the hotel has a one-star rating,
# replace them with the corresponding median calculated above.
# Apply the same process to the other four hotel star-rating groups.
DATA2$TURNOVER2023 = replace_missing_values_with_group_medians(DATA2, "TURNOVER2023", "STARS", median_turnover_by_stars)

print_variable_unique_values_and_summary(DATA2$TURNOVER2023, 'TURNOVER2023')

print("Question 1d")
# Question 1d
# Number of NAs per column: nas_per_column is a vector showing how many NAs are in each DATA2 column.
nas_per_column = colSums(is.na(DATA2))

# Keep only the variables with at least 10 NAs
columns=which(nas_per_column >= 10)
print(columns)

# Fill missing numeric columns with their median within each hotel-star group.
# This preserves differences between star categories instead of using one
# overall median for every hotel.
DATA2 = replace_column_value_with_median(DATA2, columns, "STARS")

# Save datafrane in an RDS file for backup
saveRDS(DATA2, "DATA2.rds")

# Read the RDS data file containing DATA2
DATA2 = readRDS("DATA2.rds")

attach(DATA2)
# with(DATA2, {

print_all_statistics(DATA2)

all_stats = print_all_detailed_stats(DATA2, num_of_buckets, num_rows, num_cols, open_plot)

print("Question 2a")
# Question 2a
print(calculate_cis_binom(DATA2, 'REGION_TWO'))

print("Question 2c")
# Question 2c
open_plot()
par(mfrow = c(1, 2))
mainland_turnover = DATA2$TURNOVER2023[DATA2$REGION_TWO == 'ΗΠΕΙΡΩΤΙΚΗ' & !is.na(DATA2$TURNOVER2023)]
island_turnover = DATA2$TURNOVER2023[DATA2$REGION_TWO == 'ΝΗΣΙΩΤΙΚΗ' & !is.na(DATA2$TURNOVER2023)]
qqnorm(mainland_turnover, main = "Normality check for mainland turnover")
qqline(mainland_turnover)
qqnorm(island_turnover, main = "Normality check for island turnover")
qqline(island_turnover)

print("Question 3a")
# Question 3a

result_lm = myLM(DATA2, "TURNOVER2023")

print("Question 3b")
# Question 3b

dar_watson_test(result_lm$forward_model, result_lm$backward_model, result_lm$reduced_model, open_plot)
regression_without_multicollinearity(result_lm$reduced_model)

# Improvement: consider all combinations of applying or not applying the log function
# to each variable (dependent or independent).
# With one dependent variable (TURNOVER2023) and four independent variables (significant_vars),
# there are 2^5 = 32 combinations, resulting in the regression models below.
# TODO with for loop
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, FALSE))
reduced_model_log1 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, TRUE))
reduced_model_log2 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, FALSE))
reduced_model_log3 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, TRUE))
reduced_model_log4 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, FALSE))
reduced_model_log5 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, TRUE))
reduced_model_log6 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, FALSE))
reduced_model_log7 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, TRUE))
reduced_model_log8 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, FALSE))
reduced_model_log9 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, TRUE))
reduced_model_log10 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, FALSE))
reduced_model_log11 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, TRUE))
reduced_model_log12 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, FALSE))
reduced_model_log13 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, FALSE))
reduced_model_log14 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, TRUE))
reduced_model_log15 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, TRUE))
reduced_model_log16 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, FALSE))
reduced_model_log17 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, TRUE))
reduced_model_log18 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, FALSE))
reduced_model_log19 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, TRUE))
reduced_model_log20 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, FALSE))
reduced_model_log21 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, TRUE))
reduced_model_log22 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, FALSE))
reduced_model_log23 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, TRUE))
reduced_model_log24 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, FALSE))
reduced_model_log25 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, TRUE))
reduced_model_log26 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, FALSE))
reduced_model_log27 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, TRUE))
reduced_model_log28 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, FALSE))
reduced_model_log29 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, FALSE))
reduced_model_log30 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, TRUE))
reduced_model_log31 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
DATA2_filtered_new = replace_zero_or_negative_values_with(result_lm$DATA2_filtered, 'TURNOVER2023', result_lm$significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, TRUE))
reduced_model_log32 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)

cat('\n')
cat('\n')
cat('------------\n')
cat('    AIC     \n')
cat('------------\n')
cat('\n')
cat('\n')
print(AIC(reduced_model_log1, reduced_model_log2, reduced_model_log3, reduced_model_log4, reduced_model_log5, reduced_model_log6,
	    reduced_model_log7, reduced_model_log8, reduced_model_log9, reduced_model_log10, reduced_model_log11, reduced_model_log12,
	    reduced_model_log13, reduced_model_log14, reduced_model_log15, reduced_model_log16, reduced_model_log17, reduced_model_log18,
	    reduced_model_log19, reduced_model_log20, reduced_model_log21, reduced_model_log22, reduced_model_log23, reduced_model_log24,
	    reduced_model_log25, reduced_model_log26, reduced_model_log27, reduced_model_log28, reduced_model_log29, reduced_model_log30,
	    reduced_model_log31, reduced_model_log32))
cat('\n')
cat('\n')
cat('------------\n')
cat('    BIC     \n')
cat('------------\n')
cat('\n')
cat('\n')
print(BIC(reduced_model_log1, reduced_model_log2, reduced_model_log3, reduced_model_log4, reduced_model_log5, reduced_model_log6,
	    reduced_model_log7, reduced_model_log8, reduced_model_log9, reduced_model_log10, reduced_model_log11, reduced_model_log12,
	    reduced_model_log13, reduced_model_log14, reduced_model_log15, reduced_model_log16, reduced_model_log17, reduced_model_log18,
	    reduced_model_log19, reduced_model_log20, reduced_model_log21, reduced_model_log22, reduced_model_log23, reduced_model_log24,
	    reduced_model_log25, reduced_model_log26, reduced_model_log27, reduced_model_log28, reduced_model_log29, reduced_model_log30,
	    reduced_model_log31, reduced_model_log32))
cat('\n')
cat('\n')


cat('\n')
cat('\n')
cat('-------------------------------------------------\n')
cat('    R-squared of various regression models    \n')
cat('-------------------------------------------------\n')
cat('\n')
cat('\n')
print(summary(reduced_model_log1)$adj.r.squared)
print(summary(reduced_model_log2)$adj.r.squared)
print(summary(reduced_model_log3)$adj.r.squared)
print(summary(reduced_model_log4)$adj.r.squared)
print(summary(reduced_model_log5)$adj.r.squared)
print(summary(reduced_model_log6)$adj.r.squared)
print(summary(reduced_model_log7)$adj.r.squared)
print(summary(reduced_model_log8)$adj.r.squared)
print(summary(reduced_model_log9)$adj.r.squared)
print(summary(reduced_model_log10)$adj.r.squared)
print(summary(reduced_model_log11)$adj.r.squared)
print(summary(reduced_model_log12)$adj.r.squared)
print(summary(reduced_model_log13)$adj.r.squared)
print(summary(reduced_model_log14)$adj.r.squared)
print(summary(reduced_model_log15)$adj.r.squared)
print(summary(reduced_model_log16)$adj.r.squared)
print(summary(reduced_model_log17)$adj.r.squared)
print(summary(reduced_model_log18)$adj.r.squared)
print(summary(reduced_model_log19)$adj.r.squared)
print(summary(reduced_model_log20)$adj.r.squared)
print(summary(reduced_model_log21)$adj.r.squared)
print(summary(reduced_model_log22)$adj.r.squared)
print(summary(reduced_model_log23)$adj.r.squared)
print(summary(reduced_model_log24)$adj.r.squared)
print(summary(reduced_model_log25)$adj.r.squared)
print(summary(reduced_model_log26)$adj.r.squared)
print(summary(reduced_model_log27)$adj.r.squared)
print(summary(reduced_model_log28)$adj.r.squared)
print(summary(reduced_model_log29)$adj.r.squared)
print(summary(reduced_model_log30)$adj.r.squared)
print(summary(reduced_model_log31)$adj.r.squared)
print(summary(reduced_model_log32)$adj.r.squared)


cat('\n')
cat('\n')
cat('\n')
cat('\n')
cat('--------------------------------------------------\n')
cat('    ANOVA of various regression models         \n')
cat('--------------------------------------------------\n')
cat('\n')
cat('\n')
print(anova(reduced_model_log1, reduced_model_log2, reduced_model_log3, reduced_model_log4, reduced_model_log5, reduced_model_log6, reduced_model_log7, reduced_model_log8, reduced_model_log9, reduced_model_log10, reduced_model_log11, reduced_model_log12, reduced_model_log13, reduced_model_log14, reduced_model_log15, reduced_model_log16, reduced_model_log17, reduced_model_log18, reduced_model_log19, reduced_model_log20, reduced_model_log21, reduced_model_log22, reduced_model_log23, reduced_model_log24, reduced_model_log25, reduced_model_log26, reduced_model_log27, reduced_model_log28, reduced_model_log29, reduced_model_log30, reduced_model_log31, reduced_model_log32, test = "Chisq"))

print("Question 3c")
# Question 3c
# Evaluate and select reduced_model_log10
open_plot()
par(mfrow = c(2, 2)) # Diagnostic plots
plot(reduced_model_log10, main="reduced_model_log10")

# Display the results of the reduced_model_log10 model
cat('\n')
cat('\n')
cat('---------------------------------------------------------------------------------------\n')
cat(paste('Reduced regression model (log10)\n'))
cat('---------------------------------------------------------------------------------------\n')
print(summary(reduced_model_log10))
cat('\n')
cat('\n')

print("Question 4")
# Question 4

print("Question 4a")
# Question 4a
cat('---------------------------------------------------------------------------------------\n')
cat(paste('Comparison of the average price of a double room in May by hotel operation\n'))
cat('---------------------------------------------------------------------------------------\n')

# Create a new window for plots
open_plot()
boxplot(DATA2$ARR0523 ~ DATA2$OPERATION, # draw boxplots by group
	ylab= names(DATA2$ARR0523), # rename y-axis with variable's name
	xlab= "OPERATION", main = 'ARR0523'
)

cat('--------------\n')
cat('ARR0523 - OPERATION ANOVA table\n')
cat('--------------\n')
flipper_ANOVA = aov(DATA2$ARR0523 ~ DATA2$OPERATION, data = DATA2)
print(flipper_ANOVA)
# The variance due to operation type is small relative to the residual variance, supporting the analysis above.

open_plot()
par(mfrow= c(1, 2))
hist(flipper_ANOVA$residuals)
qqplot(rnorm(length(flipper_ANOVA$residuals)), flipper_ANOVA$residuals)
cat('--------------\n')
cat('ARR0523 - OPERATION Shapiro test - Normality check\n')
cat('--------------\n')
cat('\n')
cat('\n')
print(shapiro.test(flipper_ANOVA$residuals))
cat('\n')
cat('\n')
# The W statistic is 0.72877 and the p-value is much smaller than 2.2e-16.
# This suggests that the residuals are not normally distributed. Since the p-value is extremely small,
# we reject the null hypothesis of normality.
# The residuals are not normally distributed, so the ANOVA results may be less reliable,
# because normality is a key assumption of this analysis.

cat('--------------\n')
cat('ARR0523 - OPERATION Levene test - Homogeneity of variances\n')
cat('--------------\n')
cat('\n')
cat('\n')
print(LeveneTest(DATA2$ARR0523 ~ DATA2$OPERATION))
cat('\n')
cat('\n')

cat('--------------\n')
cat('ARR0523 - OPERATION wilcox test\n')
cat('--------------\n')
cat('\n')
cat('\n')
print(wilcox.test(DATA2$ARR0523 ~ DATA2$OPERATION))
cat('\n')
cat('\n')
# The Wilcoxon rank sum test suggests that the two groups (likely SEASONAL vs. YEARROUND) do not differ significantly in terms of their distribution, as indicated by the high p-value.

cat('--------------\n')
cat('ARR0523 - OPERATION t test\n')
cat('--------------\n')
cat('\n')
cat('\n')
print(t.test(DATA2$ARR0523 ~ DATA2$OPERATION))
cat('\n')
cat('\n')

print("Question 4b")
# Question 4b
cat('--------------------------------------------------------------------------------\n')
cat('Comparison of the average price of a double room in May by hotel category\n')
cat('--------------------------------------------------------------------------------\n')

# Create a new window for plots
open_plot()

boxplot(DATA2$ARR0523 ~ DATA2$STARS, # draw boxplots by group
	ylab= names(DATA2$ARR0523), # rename y-axis with variable's name
	xlab= "STARS", main = 'ARR0523'
)

cat('\n')
cat('\n')
cat('--------------\n')
cat('ARR0523 - STARS ANOVA table\n')
cat('--------------\n')
flipper_ANOVA = aov(DATA2$ARR0523 ~ DATA2$STARS, data = DATA2)
print(flipper_ANOVA)
cat('\n')
cat('\n')

# Create a new window for plots
open_plot()
# Divide plotting area into 1 rows and 2 columns
par(mfrow = c(1, 2))

cat('\n')
cat('\n')
hist(flipper_ANOVA$residuals, main="STARS")
qqplot(rnorm(length(flipper_ANOVA$residuals)), flipper_ANOVA$residuals, main="STARS")
cat('--------------\n')
cat('ARR0523 - STARS Shapiro test - Normality check\n')
cat('--------------\n')
cat('\n')
cat('\n')
print(shapiro.test(flipper_ANOVA$residuals))
cat('\n')
cat('\n')

cat('--------------\n')
cat('ARR0523 - STARS Levene test - Homogeneity of variances\n')
cat('--------------\n')
cat('\n')
cat('\n')
print(LeveneTest(DATA2$ARR0523 ~ DATA2$STARS))
cat('\n')
cat('\n')

open_plot()
cat('\n')
cat('\n')
cat('--------------\n')
cat('ARR0523 - STARS TukeyHSD\n')
cat('--------------\n')
print(TukeyHSD(flipper_ANOVA))
plot(TukeyHSD(flipper_ANOVA))
cat('\n')
cat('\n')

#TODOcat('\n')
#cat('\n')
#cat('--------------\n')
#cat('ASSOCS - DATA2\n')
#cat('--------------\n')
#Assocs(DATA2)
#cat('\n')
#cat('\n')
# })

#cat('\n')
#cat('\n')
#cat('--------------\n')
#cat('ASSOCS - DATA1\n')
#cat('--------------\n')
#Assocs(DATA1)
#cat('\n')
#cat('\n')

# objects()
# Restore all warnings
sink()
