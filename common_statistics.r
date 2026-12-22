
#' Select an XLSX workbook with an interactive file picker.
#'
#' This is the interactive alternative to supplying `xlsx_path` through
#' `analysis_config`. It sets the working directory to the workbook's folder
#' because the analysis writes its output files there.
#'
#' @return The selected workbook path. Stops if the dialog is cancelled.
#' @details Requires the `tcltk` package and an interactive R session.
read_input = function() {
	repeat {
		# Prompt the user to select a file
		cat("Please select an xlsx file:\n")
		xlsx_path = tclvalue(tkgetOpenFile(title = "Select an .xlsx file containing the formatted data"))

		if (xlsx_path == "") {
			stop("File selection cancelled.", call. = FALSE)
		}

		if (tools::file_ext(xlsx_path) == "xlsx") {
			# Select a valid file
			break
		} else {
			cat("You must select an .xlsx file. Please try again\n")
		}
	}

	# Set the parent directory to the path of the xlsx file
	# from which the data is read
	setwd(dirname(xlsx_path))

	return(xlsx_path)
}

#' Collect Excel column settings in an interactive dialog.
#'
#' @return A list containing `colClasses` and `factor_columns` character vectors.
#' @details Both fields accept comma-separated values and are required.
read_analysis_columns = function() {
	if (!interactive()) {
		stop("Column settings can only be collected in an interactive session.", call. = FALSE)
	}
	if (!requireNamespace("tcltk", quietly = TRUE)) {
		stop("The tcltk package is required to enter column settings.", call. = FALSE)
	}

	window = tcltk::tktoplevel()
	tcltk::tkwm.title(window, "Excel column settings")
	tcltk::tkwm.protocol(window, "WM_DELETE_WINDOW", function() tcltk::tkdestroy(window))

	tcltk::tkgrid(tcltk::tklabel(
		window,
		text = "Column classes (comma-separated: numeric, character, integer, logical, Date, POSIXct)"
	), sticky = "w", padx = 8, pady = c(8, 2))
	classes_value = tcltk::tclVar("")
	classes_entry = tcltk::tkentry(window, textvariable = classes_value, width = 70)
	tcltk::tkgrid(classes_entry, sticky = "ew", padx = 8)

	tcltk::tkgrid(tcltk::tklabel(
		window,
		text = "Factor columns (comma-separated names; enter [] for none)"
	), sticky = "w", padx = 8, pady = c(8, 2))
	factors_value = tcltk::tclVar("")
	factors_entry = tcltk::tkentry(window, textvariable = factors_value, width = 70)
	tcltk::tkgrid(factors_entry, sticky = "ew", padx = 8)

	status_label = tcltk::tklabel(window, text = "Both fields are required.")
	tcltk::tkgrid(status_label, sticky = "w", padx = 8, pady = c(6, 2))

	result = NULL
	submit = function() {
		classes_text = trimws(tcltk::tclvalue(classes_value))
		factors_text = trimws(tcltk::tclvalue(factors_value))
		if (!nzchar(classes_text) || !nzchar(factors_text)) {
			tcltk::tkconfigure(status_label, text = "Both fields are required.")
			return(invisible(NULL))
		}

		classes = trimws(strsplit(classes_text, ",", fixed = TRUE)[[1]])
		factors = if (factors_text == "[]") {
			character()
		} else {
			trimws(strsplit(factors_text, ",", fixed = TRUE)[[1]])
		}
		if (any(!nzchar(classes)) || any(!classes %in% c(
			"numeric", "character", "integer", "logical", "Date", "POSIXct"
		))) {
			tcltk::tkconfigure(
				status_label,
				text = "Use supported classes: numeric, character, integer, logical, Date, POSIXct."
			)
			return(invisible(NULL))
		}
		if (any(!nzchar(factors)) || anyDuplicated(factors)) {
			tcltk::tkconfigure(
				status_label,
				text = "Factor column names must be non-empty and unique."
			)
			return(invisible(NULL))
		}

		result <<- list(colClasses = classes, factor_columns = factors)
		tcltk::tkdestroy(window)
		invisible(NULL)
	}
	ok_button = tcltk::tkbutton(window, text = "OK", command = submit)
	tcltk::tkgrid(ok_button, sticky = "e", padx = 8, pady = 8)
	tcltk::tkgrid.columnconfigure(window, 0, weight = 1)
	tcltk::tkfocus(classes_entry)
	tcltk::tkwait.window(window)

	if (is.null(result)) {
		stop("Column settings dialog was closed before both fields were provided.", call. = FALSE)
	}
	result
}

#' Convert selected data-frame columns to factors.
#'
#' Categorical columns are factors so summaries and regression treat their
#' values as categories rather than numeric measurements.
#'
#' @param data A data frame to update.
#' @param factor_columns Character vector of column names to convert.
#' @return A copy of `data` with the selected columns converted to factors.
#' @details Stops with the names of all requested columns that are absent.
convert_columns_to_factors = function(data, factor_columns) {
	missing_factor_columns = setdiff(factor_columns, names(data))
	if (length(missing_factor_columns) > 0) {
		stop(sprintf(
			"factor_columns contains names not found in the first Excel worksheet: %s.",
			paste(missing_factor_columns, collapse = ", ")
		), call. = FALSE)
	}
	for (column_name in factor_columns) {
		data[[column_name]] = as.factor(data[[column_name]])
	}
	data
}

#' Print the distinct observed values in every data-frame column.
#'
#' Useful for checking category labels, unexpected values, and data-entry
#' issues before analysis.
#'
#' @param dataframe A data frame whose columns will be inspected.
#' @return Invisibly returns `NULL`; prints each column's unique values.
print_all_unique_values_per_column = function(dataframe) {
	columns = colnames(dataframe)
	for (column in columns) {
		cat('---------------------------------------\n')
		cat(paste('    UNIQUE VALUES ', column, '\n'))
		cat('---------------------------------------\n')
		print(unique(dataframe[[column]]))
		cat('\n')
		cat('\n')
		cat('\n')
	}
}

#' Print a base R summary for every data-frame column.
#'
#' Provides a quick overview of numeric distributions and categorical
#' frequencies before more detailed statistics are calculated.
#'
#' @param dataframe A data frame whose columns will be summarized.
#' @return Invisibly returns `NULL`; prints `summary()` for each column.
print_all_summaries_per_column = function(dataframe) {
	columns = colnames(dataframe)
	for (column in columns) {
		cat('---------------------------------------\n')
		cat(paste('    SUMMARY ', column, '\n'))
		cat('---------------------------------------\n')
		print(summary(dataframe[[column]]))
		cat('\n')
		cat('\n')
		cat('\n')
	}
}

#' Print unique values and a summary for one vector.
#'
#' @param variable A vector to inspect.
#' @param variable_name A label used in the printed headings.
#' @return Invisibly returns `NULL`; prints the unique values and summary.
#' @details Use this for focused checks of derived or business-critical
#' variables without printing summaries for the whole data frame.
print_variable_unique_values_and_summary = function(variable, variable_name) {
	cat('---------------------------------------\n')
	cat(paste('    ', 'UNIQUE VALUES ', variable_name, '\n'))
	cat('---------------------------------------\n')

	print(unique(variable))

	cat('\n')
	cat('\n')
	cat('\n')

	cat('---------------------------------------\n')
	cat(paste('    ', 'SUMMARY ', variable_name, '\n'))
	cat('---------------------------------------\n')

	print(summary(variable))

	cat('\n')
	cat('\n')
	cat('\n')
}

#' Delete RDS files from the current working directory.
#'
#' @return Invisibly returns the full paths of the files it attempted to
#' remove. Each removal result is also printed.
#' @details Destructive: removes every file ending in `.rds` (case-insensitive)
#' in `getwd()`. Use only when that directory contains disposable RDS files.
delete_rds_files <- function() {

    # Find all .rds files in the current folder
    rds_files <- list.files(
        path = getwd(),
        pattern = "\\.rds$",
        full.names = TRUE,
        ignore.case = TRUE
    )

    # Delete the files
    for (file in rds_files) {
        removed <- file.remove(file)
        print(paste(file, ":", removed))
    }
    invisible(rds_files)
}

#' Calculate descriptive statistics for numeric columns.
#'
#' These measures summarize center, spread, shape, and inequality before
#' fitting models. Missing values are omitted from each calculation.
#'
#' @param data A data frame; numeric and integer columns are analyzed.
#' @return A named list of per-column named lists: `means`, `fivenum`,
#' `sample_sd`, `pop_sd`, `sample_CV`, `pop_CV`, `MAD_mean`, `MAD_median`,
#' `skews`, `kurtosis`, `ginis`, and `GEO_mean`.
#' @details Geometric means require non-negative values; negative values produce
#' `NaN`. The Gini coefficient is meaningful for non-negative measurements.
#' Stops with an informative error if a numeric column has no non-missing values.
calculate_all_basic_stats = function(data) {

    # Total number of observations in column_name
	total_count = nrow(data)

	# Initialize statistics
	fivenum = list()
	sample_sd = list()
	pop_sd1 = list()
	pop_sd2 = list()
	sample_CV = list()
	pop_CV = list()
	means = list()
	MAD_median = list()
	MAD_mean = list()
	skews = list()
	kurtosis = list()
	ginis = list()
	GEO_mean = list()

	# Get the column names from the data frame for the loop below
	columns = names(data)
	for (column in columns) {
		if (class(data[[column]]) == "numeric") {
			column_values = data[[column]][!is.na(data[[column]])]
			if (length(column_values) == 0L) {
				stop(sprintf(
					"Cannot calculate descriptive statistics: numeric column '%s' has no non-missing values.",
					column
				), call. = FALSE)
			}

			# Calculate the mean
			means[[column]] = mean(data[[column]], na.rm = TRUE)

			# Calculate the quantiles
			fivenum[[column]] = fivenum(data[[column]], na.rm = TRUE)

			# Calculate the sample standard deviation
			sample_sd[[column]] = sd(data[[column]], na.rm = TRUE)

			# Calculate the population standard deviation number1
            pop_sd1[[column]] = sd(data[[column]]*((total_count-1)/total_count), na.rm = TRUE)

			# Calculate the population standard deviation number2
			pop_sd2[[column]] = sqrt(mean((column_values - mean(column_values))^2))

			# Calculate the sample coefficient of variation
			sample_CV[[column]] = CoefVar(data[[column]], weights = NULL, unbiased = TRUE, na.rm = TRUE)

			# Calculate the population coefficient of variation
			pop_CV[[column]] = CoefVar(data[[column]], weights = NULL, unbiased = FALSE, na.rm = TRUE)

			# Calculate deviations from the mean
            MAD_mean[[column]] = MeanAD(data[[column]], weights = NULL, center = Mean, na.rm = TRUE)

            # Calculate deviations from the median
            MAD_median[[column]] = MAD(data[[column]], weights = NULL, center = Median, na.rm = TRUE, low = FALSE, high = FALSE)

            # Calculate the geometric mean
            GEO_mean[[column]] = exp(mean(log(data[[column]][!is.na(data[[column]])])))

            # Calculate skewness
            # method = 1: g_1 = m_3 / m_2^(3/2)
            # m_3 = third central moment = E[(X - mu)^3]
            # method = 3: b_1 = m_3 / s^3 = g_1 ((n-1)/n)^(3/2)
            skews[[column]] = Skew(data[[column]], weights = NULL, na.rm = TRUE, method = 3)

            # Calculate kurtosis
            # method = 1: g_2 = (m_4 / m_2^2) - 3
            # m_2 = second central moment = E[(X - mu)^2]
            # method = 3: b_2 = m_4 / s^4 - 3 = (g_2 + 3) (1 - 1/n)^2 - 3
            kurtosis[[column]] = Kurt(data[[column]], weights = NULL, na.rm = TRUE, method = 3)

            # Calculate the Gini coefficient
            ginis[[column]] = Gini(data[[column]], na.rm = TRUE)

		}
	}
	return(list(means = means, fivenum = fivenum, sample_sd = sample_sd, pop_sd1 = pop_sd1, pop_sd2 = pop_sd2, sample_CV = sample_CV, pop_CV = pop_CV, MAD_mean = MAD_mean, MAD_median = MAD_median, skews = skews, kurtosis = kurtosis, ginis = ginis, GEO_mean = GEO_mean))
}

#' Plot selected numeric columns in a grid of graphics devices.
#'
#' Boxplots show spread and outliers; histogram-density panels show the
#' distribution's shape. A fresh device is opened when a grid is full.
#'
#' @param data Data frame containing the columns to plot.
#' @param column_names Character vector of columns to consider.
#' @param plot_type Either `"boxplot"` or `"hist_density"`.
#' @param all_stats Output from [calculate_all_basic_stats()], used for the
#' histogram limits.
#' @param num_of_buckets Number of histogram bins.
#' @param num_figs_row Number of plot rows per device.
#' @param num_figs_col Number of plot columns per device.
#' @param new_plot_device Zero-argument function that opens a graphics device.
#' Defaults to `grDevices::dev.new`.
#' @return Invisibly returns `NULL`; draws plots as a side effect.
do_specific_plot_for_every_column = function(data, column_names, plot_type, all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device = grDevices::dev.new) {
	if (length(plot_type) != 1L || !plot_type %in% c("boxplot", "hist_density")) {
		stop("plot_type must be either 'boxplot' or 'hist_density'.", call. = FALSE)
	}
	if (!is.function(new_plot_device)) {
		stop("new_plot_device must be a function.", call. = FALSE)
	}
	counter = 0
	plots_per_figure = num_figs_row * num_figs_col
	# Histograms for numeric values
	for(column_name in column_names) {
		if (class(data[[column_name]]) == "numeric") {
			if (counter == 0 || counter == plots_per_figure) {
				counter = 0
				# Open a new graphics device.
				new_plot_device()

				# Divide the plotting area according to the requested grid.
				par(mfrow = c(num_figs_row, num_figs_col))
			}

			if (plot_type == 'boxplot') {
				boxplot(data[[column_name]], main=paste("BoxPlot of ", column_name))
			} else { # hist & density
				min_column_value = all_stats[['fivenum']][[column_name]][1]
				max_column_value = all_stats[['fivenum']][[column_name]][5]
				density_data = density(data[[column_name]], na.rm=TRUE, lwd = 3, col=rgb(111, 78, 55, maxColorValue = 255))
				max_y = max(density_data$y)
				hist(data[[column_name]], seq(from=min_column_value, to=max_column_value, by=(max_column_value-min_column_value)/num_of_buckets), prob=TRUE,
					col=c("blue", "red"), border="black",
					main=paste("Histogram of ", column_name),
					xlab=column_name,ylab="Frequency",
					xlim=c(min_column_value,max_column_value), ylim=c(0, max_y),
					axes=TRUE, labels=TRUE, na.rm=TRUE)
				lines(density_data)
			}

			counter = counter + 1
		}
	}

}

#' Draw boxplots and histogram-density plots for numeric columns.
#'
#' This pairs complementary views of each numeric variable: boxplots highlight
#' spread and outliers, while histograms and density curves show distribution.
#'
#' @param data Data frame to plot.
#' @param all_stats Output from [calculate_all_basic_stats()].
#' @param num_of_buckets Number of histogram bins.
#' @param num_figs_row Number of plot rows per graphics device.
#' @param num_figs_col Number of plot columns per graphics device.
#' @param new_plot_device Function that opens a graphics device; defaults to
#' `grDevices::dev.new`.
#' @return Invisibly returns `NULL`; draws plots as a side effect.
useful_plots = function(data, all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device = grDevices::dev.new) {
	column_names = names(data)

	do_specific_plot_for_every_column(data, column_names, 'boxplot', all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device)
	do_specific_plot_for_every_column(data, column_names, 'hist_density', all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device)
}

#' Print the calculated descriptive statistics for selected columns.
#'
#' @param all_stats Output from [calculate_all_basic_stats()].
#' @param column_names Character vector of column names to print. Columns
#' without numeric statistics are skipped.
#' @return Invisibly returns `NULL`; prints the available statistics.
print_statistics_for_all_columns = function(all_stats, column_names) {
	for(column_name in column_names) {
		if (column_name %in% names(all_stats[['fivenum']])) {
			cat('---------------------------------------\n')
			cat(paste('    ', 'Basic Statistics ', column_name, '\n'))
			cat('---------------------------------------\n')

			print(paste('Minimum: ', all_stats[['fivenum']][[column_name]][1]))
			print(paste('1st quartile: ', all_stats[['fivenum']][[column_name]][2]))
			print(paste('Median: ', all_stats[['fivenum']][[column_name]][3]))
			print(paste('3rd quartile: ', all_stats[['fivenum']][[column_name]][4]))
			print(paste('Maximum: ', all_stats[['fivenum']][[column_name]][5]))
			cat('\n')
			cat('\n')
			print(paste('Mean: ', all_stats[['means']][[column_name]]))
			cat('\n')
			cat('\n')
			print(paste('Sample standard deviation: ', all_stats[['sample_sd']][[column_name]]))
			cat('\n')
            cat('\n')
            print(paste('Population standard deviation 1: ', all_stats[['pop_sd1']][[column_name]]))
            cat('\n')
            cat('\n')
			print(paste('Population standard deviation 2: ', all_stats[['pop_sd2']][[column_name]]))
			cat('\n')
			cat('\n')
			print(paste('Sample coefficient of variation: ', all_stats[['sample_CV']][[column_name]]))
			cat('\n')
			cat('\n')
			print(paste('Population coefficient of variation: ', all_stats[['pop_CV']][[column_name]]))
			cat('\n')
            cat('\n')
            print(paste('Mean absolute deviation from the mean: ', all_stats[['MAD_mean']][[column_name]]))
            cat('\n')
            cat('\n')
            print(paste('Median absolute deviation: ', all_stats[['MAD_median']][[column_name]]))
            cat('\n')
            cat('\n')
            print(paste('Geometric mean: ', all_stats[['GEO_mean']][[column_name]]))
            cat('\n')
            cat('\n')
            print(paste('Kurtosis: ', all_stats[['kurtosis']][[column_name]]))
            cat('\n')
            cat('\n')
            print(paste('Skewness: ', all_stats[['skews']][[column_name]]))
            cat('\n')
            cat('\n')
            print(paste('Gini coefficient: ', all_stats[['ginis']][[column_name]]))

			cat('\n')
			cat('\n')
			cat('\n')
			cat('\n')
			cat('\n')
			cat('\n')
		}
	}
}

#' Calculate binomial confidence intervals for each observed category.
#'
#' The intervals estimate the proportion of non-missing observations belonging
#' to each category. Multiple methods are returned to make their estimates
#' available for comparison.
#'
#' @param data Data frame containing the categorical variable.
#' @param column_name Name of the categorical column.
#' @param conf_level Confidence level between 0 and 1; defaults to 0.95.
#' @param method_to_use One or more methods accepted by
#' [DescTools::BinomCI()], such as `"wilson"` or `"wald"`.
#' @return A named list indexed by observed category. Each element contains
#' the confidence-interval results returned by `DescTools::BinomCI()`.
#' @details Missing values are excluded from both the category counts and the
#' denominator; an error is raised if there are no observed values.
calculate_cis_binom = function(data, column_name, conf_level = 0.95, method_to_use = c("wald", "wilson", "agresti-coull", "jeffreys", "pratt")) {
	if (!column_name %in% names(data)) {
		stop(sprintf("Column '%s' was not found in data.", column_name), call. = FALSE)
	}
	observed_values = data[[column_name]][!is.na(data[[column_name]])]
	if (length(observed_values) == 0) {
		stop(sprintf("Column '%s' contains no observed values.", column_name), call. = FALSE)
	}
	unique_column_values = unique(observed_values)

	cis = list()
	total_count = length(observed_values)

	for (val in unique_column_values) {
		val_count = sum(observed_values == val)
		cis[[as.character(val)]] = BinomCI(
			x = val_count,
			n = total_count,
			conf.level = conf_level,
			method = method_to_use
		)
	}

	return(cis)
}

#' Replace non-positive values in columns that will be log-transformed.
#'
#' `log()` is undefined for zero and negative values. Replacing those values
#' with a small positive constant makes the requested transformations
#' computable; the input data frame is copied rather than modified in place.
#'
#' @param DATA2_filtered Data frame to copy and update.
#' @param dependent_var Name of the response column.
#' @param significant_vars Character vector of predictor columns, in the same
#' order as `apply_log_on_significant_vars`.
#' @param replacement_value Positive finite constant used in place of
#' non-positive values. It must not already occur in a column being changed.
#' @param apply_log_on_dependent Whether the response will be log-transformed.
#' @param apply_log_on_significant_vars Logical vector, or a list of scalar
#' logical values, indicating which predictors will be log-transformed.
#' Defaults to `FALSE` for every predictor.
#' @return A copy of the input data frame with requested non-positive values
#' replaced. Missing values are left unchanged.
#' @details This changes the data and therefore the fitted model's
#' interpretation; choose the replacement value based on the analysis rather
#' than treating it as a neutral cleanup.
replace_zero_or_negative_values_with = function(DATA2_filtered, dependent_var, significant_vars, replacement_value, apply_log_on_dependent = TRUE, apply_log_on_significant_vars = rep(FALSE, length(significant_vars))) {
	if (!is.numeric(replacement_value) || length(replacement_value) != 1L ||
		!is.finite(replacement_value) || replacement_value <= 0) {
		stop("replacement_value must be one positive finite number.", call. = FALSE)
	}
	if (!is.logical(apply_log_on_dependent) || length(apply_log_on_dependent) != 1L ||
		is.na(apply_log_on_dependent)) {
		stop("apply_log_on_dependent must be one non-missing logical value.", call. = FALSE)
	}
	if (is.list(apply_log_on_significant_vars)) {
		valid_flags = vapply(
			apply_log_on_significant_vars,
			function(flag) is.logical(flag) && length(flag) == 1L && !is.na(flag),
			logical(1)
		)
		if (!all(valid_flags)) {
			stop("List entries in apply_log_on_significant_vars must be scalar logical values.", call. = FALSE)
		}
		apply_log_on_significant_vars = unlist(apply_log_on_significant_vars, use.names = FALSE)
	}
	if (!is.logical(apply_log_on_significant_vars) ||
		length(apply_log_on_significant_vars) != length(significant_vars) ||
		anyNA(apply_log_on_significant_vars)) {
		stop("apply_log_on_significant_vars must contain one non-missing logical value per predictor.", call. = FALSE)
	}
	columns_to_log = significant_vars[apply_log_on_significant_vars]
	if (isTRUE(apply_log_on_dependent)) {
		columns_to_log = c(columns_to_log, dependent_var)
	}
	missing_columns = setdiff(columns_to_log, names(DATA2_filtered))
	if (length(missing_columns) > 0) {
		stop(sprintf("Columns to log were not found: %s.", paste(missing_columns, collapse = ", ")), call. = FALSE)
	}


	if (length(apply_log_on_significant_vars) != length(significant_vars)) {
		stop("Error because the list of significant vars does not have the same length with list of booleans to apply upon significat vars")
	}

	DATA2_filtered_new = DATA2_filtered
	counter = 1
	for (column_name in significant_vars) {
		if (apply_log_on_significant_vars[counter] == TRUE) {
			if (any(DATA2_filtered_new[[column_name]] == a) || any(log(DATA2_filtered_new[[column_name]]) == log(a))) {
				stop("Error message here because we cannot replace a value that already exists", column_name)
			}
			DATA2_filtered_new[[column_name]][DATA2_filtered_new[[column_name]] <= 0] = a
		}
		counter = counter + 1
	}

	if (apply_log_on_dependent == TRUE) {
		if (any(DATA2_filtered_new[[dependent_var]] == a) || any(log(DATA2_filtered_new[[dependent_var]]) == log(a))) {
			stop("Error message here because we cannot replace a value that already exists")
		}
		DATA2_filtered_new[[dependent_var]][DATA2_filtered_new[[dependent_var]] <= 0] = a
	}
	return(DATA2_filtered_new)
}

#' Calculate medians of one numeric column within groups.
#'
#' Group-specific medians preserve between-group differences better than
#' replacing every missing value with a single overall median.
#'
#' @param dataframe Data frame containing the measurement and group columns.
#' @param independent_column Name of the numeric measurement column.
#' @param dependent_column Name of the column defining groups.
#' @return A named list of medians, with one element per non-missing group.
#' @details Missing measurements are ignored when each median is calculated.
calculate_group_medians = function(dataframe, independent_column, dependent_column) {
	if (!all(c(independent_column, dependent_column) %in% names(dataframe))) {
		stop("The measurement and grouping columns must exist in dataframe.", call. = FALSE)
	}
	if (!is.numeric(dataframe[[independent_column]])) {
		stop(sprintf("Column '%s' must be numeric.", independent_column), call. = FALSE)
	}
	group_values = unique(dataframe[[dependent_column]])
	group_values = group_values[!is.na(group_values)]

	medians = lapply(group_values, function(group_value) {
		median(dataframe[[independent_column]][dataframe[[dependent_column]] == group_value], na.rm = TRUE)
	})
	names(medians) = as.character(group_values)
	medians
}

#' Impute missing measurements with their group's median.
#'
#' Use the medians returned by [calculate_group_medians()] to fill missing
#' values without changing observed values or rows whose group is missing.
#'
#' @param dataframe Data frame containing the measurement and grouping columns.
#' @param independent_column Name of the measurement column to impute.
#' @param dependent_column Name of the grouping column.
#' @param group_medians Named list of group medians, usually from
#' [calculate_group_medians()].
#' @return A vector of imputed measurement values, aligned to `dataframe` rows.
#' @details Groups without a matching median remain missing.
replace_missing_values_with_group_medians = function(dataframe, independent_column, dependent_column, group_medians) {
	if (!all(c(independent_column, dependent_column) %in% names(dataframe))) {
		stop("The measurement and grouping columns must exist in dataframe.", call. = FALSE)
	}
	independent_values = dataframe[[independent_column]]
	dependent_values = dataframe[[dependent_column]]

	for (group_value in names(group_medians)) {
		group_rows = !is.na(dependent_values) & as.character(dependent_values) == group_value
		missing_rows = is.na(independent_values) & group_rows
		independent_values[missing_rows] = group_medians[[group_value]]
	}

	independent_values
}

#' Print a compact structural and categorical overview of a data frame.
#'
#' Use this immediately after import or data preparation to expose column
#' types, sample rows, summary statistics, and observed categories.
#'
#' @param data Data frame to inspect.
#' @return Invisibly returns `NULL`; prints structure, first rows, summaries,
#' and unique values.
print_all_statistics = function(data) {
    # Describe the variables in each object and their types,
    # and show brief samples of the data (the first rows)
    # to get an idea of their values.
    print(str(data))

    # Brief samples of the data (the first rows)
    # to get an idea of their values.
    print(head(data))

    # The summary() function automatically calculates the following descriptive statistics for the vector:
    #  -> Min: the minimum value (the smallest element in the vector).
    #  -> 1st Qu: the first quartile (25th percentile).
    #  -> Median: the median (the middle value after sorting the vector).
    #  -> 3rd Qu: the third quartile (75th percentile).
    #  -> Max: the maximum value (the largest element in the vector).
    print(summary(data))
    print_all_summaries_per_column(data)

    # Print the unique values that each DATA1 variable can take.
    # In effect, this prints the domain of each DATA1 variable.
    print_all_unique_values_per_column(data)
}

#' Calculate, print, and plot detailed numeric summaries.
#'
#' This combines numeric statistics, formatted output, and distribution plots
#' so the same analysis is applied consistently to imported and prepared data.
#'
#' @param data Data frame to summarize.
#' @param num_of_buckets Number of histogram bins.
#' @param num_rows Number of plot rows per graphics device.
#' @param num_cols Number of plot columns per graphics device.
#' @param open_plot Function that opens a graphics device; defaults to
#' `grDevices::dev.new`. The API supplies a function that creates PNG files.
#' @return The named statistics list returned by
#' [calculate_all_basic_stats()].
print_all_detailed_stats = function(data, num_of_buckets, num_rows, num_cols, open_plot = grDevices::dev.new) {
    all_stats = calculate_all_basic_stats(data)
    print_statistics_for_all_columns(all_stats, names(data))

    # Useful plots for each variable
    useful_plots(data, all_stats, num_of_buckets, num_rows, num_cols, open_plot)

    return(all_stats)
}

#' Impute selected numeric columns with medians within a grouping column.
#'
#' This computes group medians itself and can process multiple measurement
#' columns in one pass. Grouping avoids flattening differences between hotel
#' star-rating classes when filling sparse values.
#'
#' @param DATA2 Data frame to copy and update.
#' @param columns Character vector of measurement column names or integer
#' column positions. Positions are resolved against `DATA2`.
#' @param specific_column_name Name of the grouping column, such as `"STARS"`.
#' @return A copy of `DATA2` with eligible missing numeric values imputed.
#' @details Non-numeric columns are left unchanged. Rows with a missing group
#' or a group whose measurements are all missing cannot be imputed.
replace_column_value_with_median = function(DATA2, columns, specific_column_name) {
	if (!specific_column_name %in% names(DATA2)) {
		stop(sprintf("Grouping column '%s' was not found.", specific_column_name), call. = FALSE)
	}
	if (is.numeric(columns)) {
		if (anyNA(columns) || any(!is.finite(columns)) ||
			any(columns != floor(columns)) ||
			any(columns < 1L | columns > ncol(DATA2))) {
			stop("Numeric columns must contain valid column positions.", call. = FALSE)
		}
		column_names = names(DATA2)[columns]
	} else if (is.character(columns)) {
		column_names = columns
	} else {
		stop("columns must be a character vector of names or integer positions.", call. = FALSE)
	}
	missing_columns = setdiff(column_names, names(DATA2))
	if (length(missing_columns) > 0) {
		stop(sprintf("Columns were not found: %s.", paste(missing_columns, collapse = ", ")), call. = FALSE)
	}

    counter = 1
    unique_column_values = unique(DATA2[[specific_column_name]])
    for(num in columns) {
        column_name = names(columns)[counter]
        # Apply only to numeric variables
        if (class(DATA2[[column_name]]) == "numeric") {
            for (unique_value in unique_column_values) {
                print(DATA2[[specific_column_name]] == as.numeric(unique_value))
                median_column_unique_value = median(DATA2[[column_name]][as.character(DATA2[[specific_column_name]]) == as.character(unique_value)], na.rm = TRUE)
                DATA2[[column_name]] = ifelse(is.na(DATA2[[column_name]]) & as.character(DATA2[[specific_column_name]]) == as.character(unique_value), median_column_unique_value, DATA2[[column_name]])
                print("next")
            }
            # DATA2[[column_name]] = ifelse(DATA2[[column_name]] < 1000 & !is.na(DATA2[[column_name]]), DATA2[[column_name]] * 1000, DATA2[[column_name]])
        }
        counter = counter + 1
    }

    return(DATA2)
}

#' Fit full, stepwise, and reduced linear regression models.
#'
#' Constant columns are removed because they cannot explain variation. Forward
#' and backward AIC stepwise selection provide candidate predictor sets; the
#' reduced model retains predictors whose backward-model p-values meet the
#' significance threshold.
#'
#' @param DATA2 Data frame containing the response and candidate predictors.
#' @param variable_name Name of the numeric response column.
#' @param significance_level Maximum p-value for retaining a predictor;
#' defaults to 0.05.
#' @return A named list containing `DATA2_filtered`, `full_model`,
#' `null_model`, `forward_model`, `backward_model`, `reduced_model`, and
#' `significant_vars`.
#' @details Prints summaries for all three selected models. Returned model
#' objects can be used for diagnostics and downstream comparisons.
myLM = function(DATA2, variable_name, significance_level = 0.05) {
	if (!variable_name %in% names(DATA2)) {
		stop(sprintf("Response column '%s' was not found in DATA2.", variable_name), call. = FALSE)
	}
	if (!is.numeric(DATA2[[variable_name]])) {
		stop(sprintf("Response column '%s' must be numeric.", variable_name), call. = FALSE)
	}
	if (!is.numeric(significance_level) || length(significance_level) != 1L ||
		!is.finite(significance_level) || significance_level < 0 ||
		significance_level > 1) {
		stop("significance_level must be a number between 0 and 1.", call. = FALSE)
	}
    DATA2_filtered = DATA2[, sapply(DATA2, function(x) length(unique(na.omit(x))) > 1), drop = FALSE]
    formula1 <- as.formula(paste(variable_name, " ~ ."))

    # Initial full model (uses all variables)
    full_model = lm(formula1, data = DATA2_filtered)

    formula2 <- as.formula(paste(variable_name, " ~ 1"))

    # Initial null model (uses only the intercept, b0)
    null_model = lm(formula2, data = DATA2_filtered)

    # Forward Stepwise Selection
    forward_model = step(null_model,
                         scope = list(lower = null_model, upper = full_model),
                         direction = "forward",
                         trace = FALSE) # Keep step-selection details out of the report.

    # Backward Stepwise Selection
    backward_model = step(full_model,
                          direction = "backward",
                          trace = FALSE) # Keep step-selection details out of the report.

    p_values = summary(backward_model)$coefficients[, 4]
    significant_vars = setdiff(
		names(p_values[p_values <= significance_level]),
		"(Intercept)"
	)
	formula = if (length(significant_vars) > 0) {
		as.formula(paste(variable_name, "~", paste(significant_vars, collapse = " + ")))
	} else {
		as.formula(paste(variable_name, "~ 1"))
	}
    reduced_model = lm(formula, data = DATA2_filtered)

    # Display the results of the forward model
    cat('\n')
    cat('\n')
    cat('---------------------------------------------------------------------------------------\n')
    cat(paste('Forward-stepwise regression model\n'))
    cat('---------------------------------------------------------------------------------------\n')
    print(summary(forward_model))
    cat('\n')
    cat('\n')

    # Display the results of the backward model
    cat('\n')
    cat('\n')
    cat('---------------------------------------------------------------------------------------\n')
    cat(paste('Backward-stepwise regression model\n'))
    cat('---------------------------------------------------------------------------------------\n')
    print(summary(backward_model))
    cat('\n')
    cat('\n')

    # Summary of the final model
    cat('\n')
    cat('\n')
    cat('---------------------------------------------------------------------------------------\n')
    cat(paste('Reduced regression model\n'))
    cat('---------------------------------------------------------------------------------------\n')
    print(summary(reduced_model))
    cat('\n')
    cat('\n')



    return(list(
        DATA2_filtered = DATA2_filtered,
        full_model = full_model,
        null_model = null_model,
        forward_model = forward_model,
        backward_model = backward_model,
        reduced_model = reduced_model,
        significant_vars = significant_vars
    ))
}

#' Plot regression diagnostics and test residual independence.
#'
#' The diagnostic panels help check linear-model assumptions for each selected
#' model. The Durbin-Watson test is then applied to the reduced model to assess
#' first-order residual autocorrelation.
#'
#' @param forward_model Linear model selected by forward stepwise selection.
#' @param backward_model Linear model selected by backward stepwise selection.
#' @param reduced_model Final reduced linear model.
#' @param open_plot Function that opens a graphics device before each panel.
#' @return Invisibly returns `NULL`; prints the Durbin-Watson test result and
#' draws diagnostic plots.
#' @details A non-significant Durbin-Watson result is not proof of independence;
#' interpret it with the model design and residual diagnostics.
dar_watson_test = function(forward_model, backward_model, reduced_model, open_plot) {

    # Final evaluation of the forward model
    open_plot()
    par(mfrow = c(2, 2)) # Diagnostic plots
    plot(forward_model, main="forward_model")

    # Final evaluation of the backward model
    open_plot()
    par(mfrow = c(2, 2)) # Diagnostic plots
    plot(backward_model, main="backward_model")

    # Final evaluation of reduced_model
    open_plot()
    par(mfrow = c(2, 2)) # Diagnostic plots
    plot(reduced_model, main="reduced_model")

    # Durbin-Watson test: residual independence
    print(dwtest(reduced_model))

}

#' Print variance inflation factors for a fitted regression model.
#'
#' VIFs summarize how much predictor collinearity inflates coefficient
#' variance. They are a diagnostic aid, not a pass/fail test.
#'
#' @param reduced_model Fitted `lm` model whose predictors are to be checked.
#' @return Invisibly returns `NULL`; prints the VIF values from `car::vif()`.
#' @details A model with no eligible predictors may not have meaningful VIF
#' values; interpret results alongside the model formula and sample size.
regression_without_multicollinearity = function(reduced_model) {
    cat('\n')
    cat('\n')
    cat('---------------------------------------------------------------------------------------\n')
    cat(paste('Regression model without multicollinearity\n'))
    cat('---------------------------------------------------------------------------------------\n')
    print(vif(reduced_model))
    cat('\n')
    cat('\n')
}

transform_to_log_lm_models = function(predictor_vars, dependent_var) {
    transformation_models = list()

    combination_count = 2^(length(predictor_vars) + 1)
    for (combination_index in seq_len(combination_count)) {
        predictor_combination_count = 2^length(predictor_vars)
        predictor_mask = (combination_index - 1) %% predictor_combination_count
        apply_log_on_dependent = combination_index <= predictor_combination_count
        predictor_log_flags = vapply(
            seq_along(predictor_vars),
            function(index) bitwAnd(predictor_mask, bitwShiftL(1, index - 1)) != 0,
            logical(1)
        )

        DATA2_filtered_new = result_lm$DATA2_filtered
        logged_columns = predictor_vars[predictor_log_flags]
        if (apply_log_on_dependent) {
            logged_columns = c(logged_columns, dependent_var)
        }
        for (column_name in unique(logged_columns)) {
            if (!is.numeric(DATA2_filtered_new[[column_name]])) {
                stop(sprintf("Cannot log-transform non-numeric column '%s'.", column_name), call. = FALSE)
            }
            if (any(DATA2_filtered_new[[column_name]] <= 0 & !is.na(DATA2_filtered_new[[column_name]]))) {
                DATA2_filtered_new[[column_name]][
                    DATA2_filtered_new[[column_name]] <= 0 & !is.na(DATA2_filtered_new[[column_name]])
                ] = a
            }
        }

        predictor_terms = predictor_vars
        predictor_terms[predictor_log_flags] = paste0("log(", predictor_vars[predictor_log_flags], ")")
        response_term = if (apply_log_on_dependent) paste0("log(", dependent_var, ")") else dependent_var
        model_formula = reformulate(predictor_terms, response = response_term)
        model_name = sprintf("combination_%d", combination_index)
        transformation_models[[model_name]] = lm(model_formula, data = DATA2_filtered_new)
    }
    return(transformation_models)
}
