required_packages <- c(
	"jsonlite", "xlsx", "DescTools", "car", "lmtest"
)
missing_packages <- required_packages[
	!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]
if (length(missing_packages) > 0) {
	stop(
		"Install the required R packages before starting the API: ",
		paste(missing_packages, collapse = ", "),
		call. = FALSE
	)
}

supported_col_classes <- c(
	"numeric", "character", "integer", "logical", "Date", "POSIXct"
)
max_excel_bytes <- 50 * 1024^2

#' Select an XLSX workbook with a file picker attached to its parent window.
#'
#' @param parent Parent Tk window that remains blocked while the picker is open.
#' @return The selected workbook path, or `NULL` if the picker is cancelled.
#' @details Requires the `tcltk` package and an interactive R session.
read_input <- function(parent) {
	if (!interactive()) {
		stop("An XLSX workbook can only be selected in an interactive session.", call. = FALSE)
	}
	if (!requireNamespace("tcltk", quietly = TRUE)) {
		stop("The tcltk package is required to select an XLSX workbook.", call. = FALSE)
	}

	repeat {
		xlsx_path <- tcltk::tclvalue(tcltk::tkgetOpenFile(
			parent = parent,
			title = "Select an .xlsx file containing the formatted data"
		))
		if (!nzchar(xlsx_path)) {
			return(NULL)
		}
		if (tolower(tools::file_ext(xlsx_path)) == "xlsx") {
			setwd(dirname(xlsx_path))
			return(xlsx_path)
		}
		tcltk::tkmessageBox(
			parent = parent,
			title = "Invalid file",
			message = "Please select an .xlsx file.",
			icon = "error",
			type = "ok"
		)
	}
}

#' Collect the workbook and column settings in an interactive dialog.
#'
#' @param xlsx_path Optional workbook path to show in the read-only field.
#' @param colClasses Optional comma-separated column classes to prefill.
#' @param factor_columns Optional factor-column names to prefill.
#' @return A list containing `xlsx_path`, `colClasses`, and `factor_columns`.
#' @details Both column settings and a workbook path are required.
read_analysis_columns <- function(
	xlsx_path = NULL,
	colClasses = NULL,
	factor_columns = NULL
) {
	if (!interactive()) {
		stop("Analysis settings can only be collected in an interactive session.", call. = FALSE)
	}
	if (!requireNamespace("tcltk", quietly = TRUE)) {
		stop("The tcltk package is required to enter analysis settings.", call. = FALSE)
	}

	window <- tcltk::tktoplevel()
	tcltk::tkwm.title(window, "Analysis settings")
	tcltk::tkwm.protocol(window, "WM_DELETE_WINDOW", function() tcltk::tkdestroy(window))

	tcltk::tkgrid(tcltk::tklabel(window, text = "Excel workbook (required)"),
		row = 0, column = 0, columnspan = 2, sticky = "w", padx = 8, pady = c(8, 2))
	xlsx_value <- tcltk::tclVar(if (is.null(xlsx_path)) "" else xlsx_path)
	xlsx_entry <- tcltk::tkentry(
		window,
		textvariable = xlsx_value,
		width = 70,
		state = "readonly"
	)
	tcltk::tkgrid(xlsx_entry, row = 1, column = 0, sticky = "ew", padx = 8)
	browse_button <- tcltk::tkbutton(window, text = "Browse...", command = function() {
		selected_path <- read_input(parent = window)
		if (!is.null(selected_path)) {
			tcltk::tclvalue(xlsx_value) <- selected_path
		}
	})
	tcltk::tkgrid(browse_button, row = 1, column = 1, sticky = "e", padx = 8)

	tcltk::tkgrid(tcltk::tklabel(
		window,
		text = "Column classes (comma-separated: numeric, character, integer, logical, Date, POSIXct)"
	), row = 2, column = 0, columnspan = 2, sticky = "w", padx = 8, pady = c(8, 2))
	classes_default <- if (is.null(colClasses)) "" else paste(colClasses, collapse = ", ")
	classes_value <- tcltk::tclVar(classes_default)
	classes_entry <- tcltk::tkentry(window, textvariable = classes_value, width = 70)
	tcltk::tkgrid(classes_entry, row = 3, column = 0, columnspan = 2, sticky = "ew", padx = 8)

	tcltk::tkgrid(tcltk::tklabel(
		window,
		text = "Factor columns (comma-separated names; enter [] for none)"
	), row = 4, column = 0, columnspan = 2, sticky = "w", padx = 8, pady = c(8, 2))
	factors_default <- if (is.null(factor_columns)) {
		""
	} else if (length(factor_columns) == 0L) {
		"[]"
	} else {
		paste(factor_columns, collapse = ", ")
	}
	factors_value <- tcltk::tclVar(factors_default)
	factors_entry <- tcltk::tkentry(window, textvariable = factors_value, width = 70)
	tcltk::tkgrid(factors_entry, row = 5, column = 0, columnspan = 2, sticky = "ew", padx = 8)

	status_label <- tcltk::tklabel(
		window,
		text = "Workbook, classes, and factor columns are required."
	)
	tcltk::tkgrid(status_label, row = 6, column = 0, columnspan = 2, sticky = "w", padx = 8, pady = c(6, 2))

	result <- NULL
	submit <- function() {
		selected_path <- trimws(tcltk::tclvalue(xlsx_value))
		classes_text <- trimws(tcltk::tclvalue(classes_value))
		factors_text <- trimws(tcltk::tclvalue(factors_value))
		if (!nzchar(selected_path) || !file.exists(selected_path) ||
			tolower(tools::file_ext(selected_path)) != "xlsx") {
			tcltk::tkconfigure(status_label, text = "Select a valid .xlsx workbook using Browse.")
			return(invisible(NULL))
		}
		if (!nzchar(classes_text) || !nzchar(factors_text)) {
			tcltk::tkconfigure(status_label, text = "Both column settings are required.")
			return(invisible(NULL))
		}

		classes <- trimws(strsplit(classes_text, ",", fixed = TRUE)[[1]])
		factors <- if (factors_text == "[]") {
			character()
		} else {
			trimws(strsplit(factors_text, ",", fixed = TRUE)[[1]])
		}
		if (any(!nzchar(classes)) || any(!classes %in% supported_col_classes)) {
			tcltk::tkconfigure(
				status_label,
				text = paste(
					"Use supported classes:",
					paste(supported_col_classes, collapse = ", ")
				)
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

		result <<- list(
			xlsx_path = selected_path,
			colClasses = classes,
			factor_columns = factors
		)
		tcltk::tkdestroy(window)
		invisible(NULL)
	}
	ok_button <- tcltk::tkbutton(window, text = "OK", command = submit)
	tcltk::tkgrid(ok_button, row = 7, column = 1, sticky = "e", padx = 8, pady = 8)
	tcltk::tkgrid.columnconfigure(window, 0, weight = 1)
	tcltk::tkfocus(classes_entry)
	tcltk::tkwait.window(window)

	if (is.null(result)) {
		stop("Analysis settings dialog was closed before required fields were provided.", call. = FALSE)
	}
	result
}

project_dir <- Sys.getenv("DATA_STATS_PROJECT_DIR", unset = "")
if (!nzchar(project_dir)) {
	source_paths <- vapply(sys.frames(), function(frame) {
		if (is.null(frame$ofile)) "" else frame$ofile
	}, character(1))
	source_paths <- source_paths[grepl("(^|[\\\\/])UI\\.r$", source_paths)]
	project_dir <- if (length(source_paths) > 0L) {
		dirname(normalizePath(tail(source_paths, 1L)))
	} else {
		getwd()
	}
}
analysis_script <- file.path(project_dir, "basic_hotel_statistics_english.r")
if (!file.exists(analysis_script)) {
	stop("basic_hotel_statistics_english.r was not found beside UI.r.", call. = FALSE)
}

query_value <- function(request, name, default) {
	value <- request$argsQuery[[name]]
	if (is.null(value) || length(value) != 1L || is.na(value) || !nzchar(value)) {
		return(default)
	}
	as.character(value)
}

parse_positive_number <- function(request, name, default, integer = FALSE) {
	value <- query_value(request, name, as.character(default))
	parsed <- suppressWarnings(as.numeric(value))
	if (length(parsed) != 1L || is.na(parsed) || !is.finite(parsed) ||
		parsed <= 0 || (integer &&
			(parsed != floor(parsed) || parsed > .Machine$integer.max))) {
		stop(sprintf(
			"Query parameter '%s' must be a positive %s.",
			name,
			if (integer) "integer" else "number"
		), call. = FALSE)
	}
	if (integer) as.integer(parsed) else parsed
}

parse_nonnegative_integer <- function(request, name, default) {
	value <- query_value(request, name, as.character(default))
	parsed <- suppressWarnings(as.numeric(value))
	if (length(parsed) != 1L || is.na(parsed) || !is.finite(parsed) ||
		parsed < 0 || parsed != floor(parsed) || parsed > .Machine$integer.max) {
		stop(sprintf(
			"Query parameter '%s' must be a non-negative integer.",
			name
		), call. = FALSE)
	}
	as.integer(parsed)
}

parse_string_array <- function(request, name, default, allow_empty = FALSE) {
	value <- query_value(request, name, NULL)
	if (is.null(value)) {
		return(default)
	}
	values <- tryCatch(
		jsonlite::fromJSON(value, simplifyVector = FALSE),
		error = function(error) NULL
	)
	valid_values <- is.list(values) && is.null(names(values)) &&
		(allow_empty || length(values) > 0L) &&
		all(vapply(values, function(item) {
			is.character(item) && length(item) == 1L &&
				!is.na(item) && nzchar(item)
		}, logical(1)))
	if (!valid_values) {
		stop(sprintf(
			"Query parameter '%s' must be a %sJSON array of non-empty strings.",
			name,
			if (allow_empty) "" else "non-empty "
		), call. = FALSE)
	}
	if (length(values) == 0L) {
		return(character())
	}
	unlist(values, use.names = FALSE)
}

parse_col_classes <- function(request) {
	classes <- parse_string_array(request, "colClasses", NULL)
	if (is.null(classes)) {
		stop("Query parameter 'colClasses' is required.", call. = FALSE)
	}
	if (any(!classes %in% supported_col_classes)) {
		stop(sprintf(
			"Each colClasses entry must be one of: %s.",
			paste(supported_col_classes, collapse = ", ")
		), call. = FALSE)
	}
	classes
}

parse_factor_columns <- function(request) {
	columns <- parse_string_array(
		request, "factor_columns", NULL, allow_empty = TRUE
	)
	if (is.null(columns)) {
		stop("Query parameter 'factor_columns' is required.", call. = FALSE)
	}
	if (anyDuplicated(columns)) {
		stop("'factor_columns' must not contain duplicate column names.", call. = FALSE)
	}
	columns
}

log_analysis_output <- function(path) {
	connection <- file(path, open = "rt")
	on.exit(close(connection), add = TRUE)

	repeat {
		line <- readLines(connection, n = 1L, warn = FALSE)
		if (length(line) == 0L) {
			break
		}
		cat(
			"[", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "] ",
			line, "\n", sep = ""
		)
	}
}

escape_html <- function(text) {
	text <- gsub("&", "&amp;", text, fixed = TRUE)
	text <- gsub("<", "&lt;", text, fixed = TRUE)
	text <- gsub(">", "&gt;", text, fixed = TRUE)
	text <- gsub("\"", "&quot;", text, fixed = TRUE)
	gsub("'", "&#39;", text, fixed = TRUE)
}

build_analysis_report <- function(analysis_path, clean_path, report_path, plots_dir) {
	input <- file(analysis_path, open = "rt", encoding = "UTF-8")
	clean <- file(clean_path, open = "wt", encoding = "UTF-8")
	report <- file(report_path, open = "wt", encoding = "UTF-8")
	on.exit({
		close(input)
		close(clean)
		close(report)
	}, add = TRUE)

	writeLines(c(
		"<!doctype html>",
		"<html lang=\"en\">",
		"<head>",
		"<meta charset=\"utf-8\">",
		"<title>Statistical analysis report</title>",
		"<style>body{font-family:Arial,sans-serif;margin:2rem}pre{white-space:pre-wrap;font-family:Consolas,monospace}figure{margin:2rem 0}img{max-width:100%;height:auto}figcaption{color:#555}</style>",
		"</head>",
		"<body>",
		"<h1>Statistical analysis report</h1>"
	), report)

	in_pre <- FALSE
	repeat {
		line <- readLines(input, n = 1L, warn = FALSE)
		if (length(line) == 0L) {
			break
		}

		marker <- regmatches(
			line,
			regexec("^\\[\\[ANALYSIS_PLOT:([0-9]{3})\\]\\]$", line)
		)[[1]]
		if (length(marker) > 0L) {
			if (in_pre) {
				writeLines("</pre>", report)
				in_pre <- FALSE
			}
			plot_number <- marker[[2]]
			plot_name <- paste0("plot-", plot_number, ".png")
			if (!file.exists(file.path(plots_dir, plot_name))) {
				stop("A plot referenced by the analysis transcript is missing: ", plot_name, call. = FALSE)
			}
			writeLines(c(
				"<figure>",
				sprintf("<img src=\"%s\" alt=\"Analysis figure %s\">", plot_name, plot_number),
				sprintf("<figcaption>Figure %s</figcaption>", plot_number),
				"</figure>"
			), report)
		} else {
			writeLines(line, clean)
			if (!in_pre) {
				writeLines("<pre>", report)
				in_pre <- TRUE
			}
			writeLines(escape_html(line), report)
		}
	}

	if (in_pre) {
		writeLines("</pre>", report)
	}
	writeLines(c("</body>", "</html>"), report)
}

run_analysis <- function(excel_bytes, parameters) {
	working_dir <- tempfile("data-analysis-")
	if (!dir.create(working_dir)) {
		stop("Could not create a temporary analysis directory.", call. = FALSE)
	}
	on.exit(unlink(working_dir, recursive = TRUE), add = TRUE)

	plots_dir <- file.path(working_dir, "plots")
	if (!dir.create(plots_dir)) {
		stop("Could not create the plot directory.", call. = FALSE)
	}
	xlsx_path <- file.path(working_dir, "input.xlsx")
	output_path <- file.path(working_dir, "analysis.txt")
	clean_output_path <- file.path(working_dir, "analysis-clean.txt")
	report_path <- file.path(working_dir, "analysis-report.html")
	zip_path <- file.path(working_dir, "analysis-results.zip")
	writeBin(excel_bytes, xlsx_path)

	plot_number <- 0L
	plot_devices <- integer()
	open_plot <- function(...) {
		plot_number <<- plot_number + 1L
		plot_path <- file.path(plots_dir, sprintf("plot-%03d.png", plot_number))
		cat(sprintf("\n[[ANALYSIS_PLOT:%03d]]\n", plot_number))
		grDevices::png(filename = plot_path, width = 1600, height = 1000, res = 144)
		plot_devices <<- c(plot_devices, grDevices::dev.cur())
		invisible(grDevices::dev.cur())
	}
	close_plot_devices <- function() {
		open_devices <- grDevices::dev.list()
		for (device in rev(plot_devices)) {
			if (!is.null(open_devices) && device %in% open_devices) {
				grDevices::dev.off(device)
			}
		}
		plot_devices <<- integer()
	}

	sink_depth <- sink.number()
	on.exit({
		while (sink.number() > sink_depth) {
			sink()
		}
		close_plot_devices()
		unlink(working_dir, recursive = TRUE)
	}, add = FALSE)

	analysis_env <- new.env(parent = globalenv())
	analysis_env$analysis_config <- c(parameters, list(
		xlsx_path = xlsx_path,
		output_path = output_path,
		split_output = FALSE,
		open_plot = open_plot
	))
	source(analysis_script, local = analysis_env)
	close_plot_devices()
	build_analysis_report(
		output_path, clean_output_path, report_path, plots_dir
	)
	if (!file.copy(clean_output_path, output_path, overwrite = TRUE)) {
		stop("Could not remove plot markers from analysis.txt.", call. = FALSE)
	}
	unlink(clean_output_path)
	log_analysis_output(output_path)

	# The analysis script saves these backups in the user's home directory.
	rds_files <- c("DATA1.rds", "DATA2.rds")
	rds_source_paths <- file.path(path.expand("~"), rds_files)
	missing_rds_files <- rds_files[!file.exists(rds_source_paths)]
	if (length(missing_rds_files) > 0L) {
		stop(
			"Expected RDS output files were not created: ",
			paste(missing_rds_files, collapse = ", "),
			call. = FALSE
		)
	}
	if (!all(file.copy(
		rds_source_paths,
		file.path(working_dir, rds_files),
		overwrite = TRUE
	))) {
		stop("Could not copy the RDS output files into the result archive.", call. = FALSE)
	}

	plot_files <- sort(list.files(
		plots_dir, pattern = "\\.png$", full.names = TRUE
	))
	archive_files <- c(
		"analysis.txt",
		"analysis-report.html",
		rds_files,
		paste0("plots/", basename(plot_files))
	)
	zip::zip(
		zip_path,
		archive_files,
		root = working_dir,
		mode = "cherry-pick",
		include_directories = FALSE
	)
	zip_size <- file.info(zip_path)$size
	readBin(zip_path, what = "raw", n = as.integer(zip_size))
}

uploaded_excel_bytes <- function(request) {
	content_type <- request$HTTP_CONTENT_TYPE
	if (is.null(content_type)) {
		content_type <- ""
	}

	if (grepl("^multipart/", content_type, ignore.case = TRUE)) {
		part <- request$body[["xlsx"]]
		if (!is.list(part) || !is.raw(part$value)) {
			stop("Multipart requests must include an XLSX file field named 'xlsx'.", call. = FALSE)
		}
		return(part$value)
	}

	request$bodyRaw
}

#* API health check
#* @get /health
function() {
	list(status = "ok")
}

#* Run the statistical analysis on an uploaded XLSX workbook.
#* @param a Positive replacement value used by the log-transformed models.
#* @param num_of_buckets Positive integer number of histogram buckets.
#* @param colClasses Required URL-encoded JSON array with one R type per Excel column.
#* @param factor_columns Required URL-encoded JSON array of column names to convert to factors. Use [] for none.
#* @param num_rows Number of plot rows per figure.
#* @param num_cols Number of plot columns per figure.
#* @param nas_limit Minimum number of missing values required to replace a column.
#* @param xlsx:file* XLSX workbook to analyze.
#* @parser multi
#* @parser octet
#* @serializer octet
#* @post /analyze
function(req, res, colClasses, factor_columns, xlsx = NULL) {
	excel_bytes <- uploaded_excel_bytes(req)
	if (!is.raw(excel_bytes) || length(excel_bytes) < 4L ||
		length(excel_bytes) > max_excel_bytes ||
		!identical(excel_bytes[1:2], as.raw(c(0x50, 0x4b)))) {
		stop(
			"Request body must be an XLSX workbook no larger than 50 MiB.",
			call. = FALSE
		)
	}

	parameters <- list(
		a = parse_positive_number(req, "a", 1.00001),
		num_of_buckets = parse_positive_number(
			req, "num_of_buckets", 10, integer = TRUE
		),
		colClasses = parse_col_classes(req),
		factor_columns = parse_factor_columns(req),
		num_rows = parse_positive_number(req, "num_rows", 2, integer = TRUE),
		num_cols = parse_positive_number(req, "num_cols", 3, integer = TRUE),
		nas_limit = parse_nonnegative_integer(req, "nas_limit", 10)
	)
	result <- run_analysis(excel_bytes, parameters)
	plumber::as_attachment(result, "analysis-results.zip")
}
