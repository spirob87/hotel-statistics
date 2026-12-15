
# Prompt until the user selects an xlsx file; cancelling exits with an error.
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

# Validate requested names and convert matching columns to factors.
# Report all missing names together, then return the updated data frame.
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

# print all the unique values of each variable of a given dataframe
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

# print all the summaries of each variable of a given dataframe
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

# print all the unique values and the summary of a variable of a given variable name
print_variable_unique_values_and_summary = function(variable, variable_name) {
	# Return the values and summary of the variable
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

# Delete all RDS files in the current folder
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

calculate_all_basic_stats = function(data) {
	# Total number of observations in column_name
	total_count = nrow(data)

	# Initialize statistics
	fivenum = list()
	sample_sd = list()
	pop_sd = list()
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
			# Calculate the mean
			means[[column]] = mean(data[[column]], na.rm = TRUE)

			# Calculate the quantiles
			fivenum[[column]] = fivenum(data[[column]], na.rm = TRUE)

			# Calculate the sample standard deviation
			sample_sd[[column]] = sd(data[[column]], na.rm = TRUE)

			# Calculate the population standard deviation
			pop_sd[[column]] = sd(data[[column]]*((total_count-1)/total_count), na.rm = TRUE)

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
	return(list(means = means, fivenum = fivenum, sample_sd = sample_sd, pop_sd = pop_sd, sample_CV = sample_CV, pop_CV = pop_CV, MAD_mean = MAD_mean, MAD_median = MAD_median, skews = skews, kurtosis = kurtosis, ginis = ginis, GEO_mean = GEO_mean))
}

# For each column, display the plot type specified by the plot_type variable.
# Plots are arranged in the requested grid and opened on a new graphics device.
do_specific_plot_for_every_column = function(data, column_names, plot_type, all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device = grDevices::dev.new) {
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

useful_plots = function(data, all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device = grDevices::dev.new) {

	# Get the column names from the data frame
	column_names = names(data)

	do_specific_plot_for_every_column(data, column_names, 'boxplot', all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device)
	do_specific_plot_for_every_column(data, column_names, 'hist_density', all_stats, num_of_buckets, num_figs_row, num_figs_col, new_plot_device)
}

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
			print(paste('Population standard deviation: ', all_stats[['pop_sd']][[column_name]]))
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

#
# Calculate confidence intervals for each specified method based on the binomial proportions of the variable's values.
#
# Parameters:
#
# Default confidence level: 0.95
# Default value: a list containing all methods requested in question 2a
# data is the data frame
# column_name is the variable whose value proportions are used to calculate confidence intervals
#
# Returns a list of lists, where each item is a vector with three components:
# confidence level, lower confidence interval bound, and upper confidence interval bound
#
calculate_cis_binom = function(data, column_name, conf_level = 0.95, method_to_use = c("wald", "wilson", "agresti-coull", "jeffreys", "pratt")) {
	# Find the unique values of the specified column_name
	unique_column_values = unique(data[[column_name]])

	# Initialize the confidence interval list
	cis = list()

	# Total number of observations in column_name
	total_count = nrow(data)

	# For each unique value of the specified column_name
	for (val in unique_column_values) {

		# a. Count the observations where the variable has value val
		val_count = sum(data[[column_name]] == val)

		# b. Calculate and store confidence intervals for all five methods specified in question 2a
		cis[[val]] = BinomCI(x = val_count, n = total_count, conf_level, method = method_to_use)
	}

	return(cis)
}

# dependent = 'TURNOVER2023'
# a = 1.00001
# = as.list(rep(TRUE, length(significant_vars)))
replace_zero_or_negative_values_with = function(DATA2_filtered, dependent_var, significant_vars, a, apply_log_on_dependent=TRUE, apply_log_on_significant_vars) {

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

# Find the median of TURNOVER2023 for each group
# where the star rating is 1, 2, 3, 4, or 5.
# There are five medians in total, one for each
# TURNOVER2023 group with the corresponding star rating.
calculate_group_medians = function(dataframe, independent_column, dependent_column) {
	group_values = unique(dataframe[[dependent_column]])
	group_values = group_values[!is.na(group_values)]

	medians = lapply(group_values, function(group_value) {
		median(dataframe[[independent_column]][dataframe[[dependent_column]] == group_value], na.rm = TRUE)
	})
	names(medians) = as.character(group_values)
	medians
}

# For each group of NA values in TURNOVER2023 where the data has a one-star rating,
# replace them with the corresponding median calculated above.
# Apply the same process to the other four data star-rating groups.
replace_missing_values_with_group_medians = function(dataframe, independent_column, dependent_column, group_medians) {
	independent_values = dataframe[[independent_column]]
	dependent_values = dataframe[[dependent_column]]

	for (group_value in names(group_medians)) {
		group_rows = !is.na(dependent_values) & as.character(dependent_values) == group_value
		missing_rows = is.na(independent_values) & group_rows
		independent_values[missing_rows] = group_medians[[group_value]]
	}

	independent_values
}

print_all_statistics = function(data) {
    # Describe the variables in each object and their types,
    # and show brief samples of the data (the first rows)
    # to get an idea of their values.
    str(data)

    # Brief samples of the data (the first rows)
    # to get an idea of their values.
    head(data)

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

print_all_detailed_stats = function(data, all_stats, num_of_buckets, num_rows, num_cols, open_plot) {
    # Initialize variables for the following with statement
    all_stats = NULL

    # Calculate various statistics for DATA2
    all_stats = calculate_all_basic_stats(data)
    print_statistics_for_all_columns(all_stats, names(data))

    # Useful plots for each variable
    useful_plots(data, all_stats, num_of_buckets, num_rows, num_cols, open_plot)

    return(all_stats)
}

replace_column_value_with_median = function(DATA2, columns, specific_column_name) {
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

myLM = function(DATA2, variable_name, open_plot, conf_level = 0.05) {
    # Keep only columns with more than one unique value
    DATA2_filtered = DATA2[, sapply(DATA2, function(x) length(unique(na.omit(x))) > 1)]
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
                         trace = FALSE) # Enable printing of steps

    # Backward Stepwise Selection
    backward_model = step(full_model,
                          direction = "backward",
                          trace = FALSE) # Enable printing of steps

    # Check for significant variables (p-value < 0.05)
    # Store the p-values
    p_values = summary(backward_model)$coefficients[, 4] # 4th column: p-values

    # Select variables with p-value <= 0.05
    significant_vars = names(p_values[p_values <= conf_level])

    # Rebuild the model using the significant variables
    formula = as.formula(paste(paste(variable_name, " ~"), paste(significant_vars, collapse = " + ")))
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

regression_without_multicollinearity = function(reduced_model) {
    # No multicollinearity: independent variables should not be excessively correlated with one another.
    cat('\n')
    cat('\n')
    cat('---------------------------------------------------------------------------------------\n')
    cat(paste('Regression model without multicollinearity\n'))
    cat('---------------------------------------------------------------------------------------\n')
    print(vif(reduced_model))
    cat('\n')
    cat('\n')
}