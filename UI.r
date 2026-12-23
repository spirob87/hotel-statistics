# This file defines the Plumber API and the interactive workbook/settings
# dialogs used by the standalone analysis script.
#* @apiTitle Hotel Statistics API
#* @apiDescription Analyze an uploaded hotel workbook. The analyze operation
#*   requires an XLSX workbook, an R type for every worksheet column, and the
#*   names of columns that should be treated as categorical factors.

# Packages needed by the analysis script when it is run as an API request.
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

# These are the R column types that both the API and interactive dialog accept.
supported_col_classes <- c(
	"numeric", "character", "integer", "logical", "Date", "POSIXct"
)
# Reject oversized workbook requests before copying their contents to disk.
max_excel_bytes <- 50 * 1024^2

#' Select an XLSX workbook with a file picker attached to its parent window.
#'
#' @param parent Tk window that owns the picker. The parent cannot be used while
#'   its file picker is open.
#' @return The selected workbook's full path, or `NULL` if the user cancels.
#' @details Retries after an invalid extension. A valid selection changes the
#'   working directory to the workbook's folder so interactive output files
#'   are written alongside the workbook. Requires `tcltk` and an interactive
#'   session.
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
#' @param xlsx_path Optional existing workbook path used to prefill the
#'   read-only path field.
#' @param colClasses Optional vector of R column types used to prefill the
#'   classes field. Types correspond positionally to worksheet columns.
#' @param factor_columns Optional vector of column names used to prefill the
#'   factor field. An empty vector is displayed as `[]`, meaning no columns
#'   should be converted to factors.
#' @return A list with `xlsx_path` (the selected workbook path), `colClasses`
#'   (one supported R type per worksheet column), and `factor_columns` (the
#'   selected categorical column names).
#' @details The workbook path is read-only and can only be set with **Browse**,
#'   which calls \code{read_input()}. Class and factor lists are
#'   comma-separated.
#'   The user cannot submit until all required values are valid; unsupported
#'   types, empty entries, and duplicate factor names are rejected in the
#'   dialog. Requires `tcltk` and an interactive session.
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
		# Keep the dialog open until the workbook and both mappings are valid.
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

# Resolve application files once, independently of any later workbook or
# request working-directory changes.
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

#' Read one non-empty query parameter or use its default.
#'
#' @param request Plumber request containing query arguments.
#' @param name Name of the query parameter.
#' @param default Value returned when the parameter is absent or empty.
#' @return A scalar character value or \code{default}.
query_value <- function(request, name, default) {
	value <- request$argsQuery[[name]]
	if (is.null(value) || length(value) != 1L || is.na(value) || !nzchar(value)) {
		return(default)
	}
	as.character(value)
}

#' Parse a strictly positive numeric query parameter.
#'
#' @param request Plumber request containing query arguments.
#' @param name Name of the query parameter.
#' @param default Default value when the parameter is absent.
#' @param integer Whether the result must be a whole number within R's integer
#'   range.
#' @return A positive numeric or integer value.
#' @details Invalid, infinite, non-positive, or non-integer values (when
#'   \code{integer = TRUE}) stop the request with a parameter-specific error.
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

#' Parse an integer query parameter that may be zero.
#'
#' @param request Plumber request containing query arguments.
#' @param name Name of the query parameter.
#' @param default Default value when the parameter is absent.
#' @return A non-negative integer.
#' @details Rejects negative, fractional, infinite, and out-of-range values.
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

#' Parse a JSON query parameter containing strings.
#'
#' @param request Plumber request containing query arguments.
#' @param name Name of the query parameter.
#' @param default Value to return when the parameter is absent.
#' @param allow_empty Whether an explicitly supplied empty JSON array is valid.
#' @return A character vector.
#' @details Each item must be a non-empty JSON string. Malformed JSON, other
#'   JSON types, and empty arrays (unless allowed) stop the request.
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

#' Parse and validate the required worksheet column types.
#'
#' @param request Plumber request containing the \code{colClasses} query.
#' @return A character vector containing supported R column types.
#' @details Requires a non-empty JSON string array. Its length is checked
#'   against the uploaded worksheet after import.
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

#' Parse and validate the required factor-column names.
#'
#' @param request Plumber request containing the \code{factor_columns} query.
#' @return A character vector of column names; an explicit \code{[]} returns an
#'   empty vector and means no conversion is requested.
#' @details The field itself is required. Duplicate names are rejected here;
#'   missing names in the workbook are reported by the analysis helper.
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

#' Copy the analysis transcript into the service log.
#'
#' @param path Text file written by the analysis script.
#' @return Invisibly returns \code{NULL}.
#' @details Reads and logs one line at a time so the analysis can be observed
#'   while a request is being processed.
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

#' Escape plain text before embedding it in an HTML text node.
#'
#' @param text Character text to escape.
#' @return HTML-safe text with markup-sensitive characters encoded.
escape_html <- function(text) {
	text <- gsub("&", "&amp;", text, fixed = TRUE)
	text <- gsub("<", "&lt;", text, fixed = TRUE)
	text <- gsub(">", "&gt;", text, fixed = TRUE)
	text <- gsub("\"", "&quot;", text, fixed = TRUE)
	gsub("'", "&#39;", text, fixed = TRUE)
}

#' Turn the analysis transcript and captured plots into an HTML report.
#'
#' @param analysis_path Printed transcript produced by the analysis script.
#' @param clean_path Destination for the transcript with plot markers removed.
#' @param report_path Destination for the HTML report.
#' @param plots_dir Directory containing the PNGs referenced by plot markers.
#' @return Invisibly returns \code{NULL}; writes the cleaned transcript and
#'   report to the supplied paths.
#' @details Each \code{[[ANALYSIS_PLOT:NNN]]} marker is replaced by the
#'   corresponding plot image. A missing referenced image is an error. All
#'   other transcript lines are escaped before being placed in the HTML report.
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

#' Run one workbook analysis and package its outputs.
#'
#' @param excel_bytes Raw bytes of an XLSX workbook.
#' @param parameters List of validated analysis options. It must include
#'   \code{colClasses} and \code{factor_columns}; optional settings include
#'   \code{a}, \code{num_of_buckets}, \code{num_rows}, \code{num_cols}, and
#'   \code{nas_limit}.
#' @return Raw bytes of a ZIP archive containing the analysis transcript, HTML
#'   report, RDS snapshots, and captured PNG plots.
#' @details Creates a unique temporary directory for each request, writes the
#'   uploaded workbook there, and runs the analysis script in an isolated
#'   environment with service-specific paths and a plot-capture function.
#'   The transcript is logged and converted to HTML before the results are
#'   archived. The temporary directory, output sink, and plot devices are
#'   cleaned up on both success and failure.
run_analysis <- function(excel_bytes, parameters) {
	# All intermediate and final files for this request stay in this directory.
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
		# The report builder replaces this transcript marker with the saved PNG.
		cat(sprintf("\n[[ANALYSIS_PLOT:%03d]]\n", plot_number))
		grDevices::png(filename = plot_path, width = 1600, height = 1000, res = 144)
		plot_devices <<- c(plot_devices, grDevices::dev.cur())
		invisible(grDevices::dev.cur())
	}
	close_plot_devices <- function() {
		# Close only devices created by this request, not unrelated R devices.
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
		# Restore process resources even if sourcing or packaging the analysis fails.
		while (sink.number() > sink_depth) {
			sink()
		}
		close_plot_devices()
		unlink(working_dir, recursive = TRUE)
	}, add = FALSE)

	# Keep analysis objects out of the Plumber handler's environment.
	analysis_env <- new.env(parent = globalenv())
	analysis_env$analysis_config <- c(parameters, list(
		xlsx_path = xlsx_path,
		output_path = output_path,
		output_dir = working_dir,
		script_dir = project_dir,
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

	rds_files <- c("DATA1.rds", "DATA2.rds")
	rds_source_paths <- file.path(working_dir, rds_files)
	missing_rds_files <- rds_files[!file.exists(rds_source_paths)]
	if (length(missing_rds_files) > 0L) {
		stop(
			"Expected RDS output files were not created: ",
			paste(missing_rds_files, collapse = ", "),
			call. = FALSE
		)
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

#' Extract workbook bytes from a supported HTTP request body.
#'
#' @param request Plumber request with multipart or raw-binary body content.
#' @return Raw XLSX bytes.
#' @details Multipart requests must provide a file part named \code{xlsx};
#'   non-multipart requests are treated as raw XLSX bodies. This helper extracts
#'   bytes only. The route validates the XLSX signature and upload size.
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

#* Check that the Hotel Statistics API is running.
#*
#* Returns a small status value without accessing analysis data.
#* @get /health
function() {
	list(status = "ok")
}

#* Run the statistical analysis on an uploaded XLSX workbook.
#* Accepts a workbook upload and analysis options, then returns a ZIP archive
#* containing the text results, HTML report, data snapshots, and plots.
#* @param a Positive replacement value used by log-transformed models. Default: 1.00001.
#* @param num_of_buckets Positive integer number of histogram buckets. Default: 10.
#* @param colClasses Required URL-encoded JSON string array with one supported R type per worksheet column, in worksheet order.
#* @param factor_columns Required URL-encoded JSON string array of worksheet column names to convert to factors. Use [] for none.
#* @param num_rows Positive integer number of plot rows per figure. Default: 2.
#* @param num_cols Positive integer number of plot columns per figure. Default: 3.
#* @param nas_limit Non-negative integer minimum NA count for a column to be imputed. Default: 10.
#* @param xlsx:file* Required XLSX workbook, no larger than 50 MiB. Raw XLSX request bodies are also accepted by clients.
#* @response 200 Returns the analysis ZIP archive as an attachment.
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
