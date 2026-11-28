# Version της R, που το παρόν πρόγραμμα τρέχει: version 4.2.0 (2022-04-22 ucrt)

# Καθάρισμα της μνήμης του workspace
rm(list = ls())

# Απενεργοποίηση όλων των warnings (κυρίως επειδή βγαίνουν από τα import με την εντολή library)
options(warn = -1)

# Παίρνω από τις μεταβλητές περιβάλλοντος την JAVA_HOME για να ελέγξω
# αν υπάρχει ήδη. Αν όντως υπάρχει ήδη τότε δε την εισάγω. Αν δεν υπάρχει
# πρέπει να την εισάγω
JAVA_PATH_DEF = Sys.getenv("JAVA_HOME")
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

# Αρχικοποιώ τη μεταβλητή περιβάλλοντος JAVA_HOME
Sys.setenv(JAVA_HOME = JAVA_PATH_DEF)  # Replace with your Java installation path

# Διάβασμα σε μεταβλητή της μεταβλητής περιβάλλοντος PATH
path_pc = Sys.getenv("PATH")
print(path_pc)

# Ελέγχω αν η μεταβλητή περιβάλλοντος JAVA_HOME είναι ορισμένη μέσα στο PATH. ΑΝ οχι τότε την προσθέτω όπως κάναμε παραπάνω
# Βάζω το bin path της JAVA_HOME στη μεταβλητή περιβάλλοντος PATH. Οι μεταβλητές περιβάλλοντος στο PATH είναι διαχωρισμένες με το ;
if (grepl(JAVA_PATH_DEF, path_pc)) {
	# Append Java bin directory to PATH
	# Βάζω το bin path της JAVA_HOME στη μεταβλητή περιβάλλοντος PATH. Οι μεταβλητές περιβάλλοντος στο PATH είναι διαχωρισμένες με το ;
	Sys.setenv(PATH = paste(Sys.getenv("PATH"), paste(JAVA_PATH_DEF, "\\bin", sep = ""), sep = ";"))
}

# Εγκατάσταση των πακέτων. Η εγκατάσταση γίνεται μόνο αν δεν υπάρχουν
if (!requireNamespace("xlsx", quietly = TRUE)) {
  install.packages("xlsx", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("DescTools", quietly = TRUE)) {
  install.packages("DescTools", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("tcltk", quietly = TRUE)) {
  install.packages("tcltk", repos = "https://cran.rstudio.com/")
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

# Εισαγωγή Βιβλιοθηκών xlsx και DescTools
library(xlsx)
library(DescTools)
# Χρησιμοποιώντας την βιβλιοθήκη tcltk για παράθυρο επιλογής αρχείου με τίτλο
library(tcltk)
# Για έλεγχο πολυσυγγραμικότητας στο μοντέλο παλινδρόμησης
library(car)
# Ανεξαρτησία των Υπολοίπων (Residuals)
library(lmtest)
# Χρήση κλάσεων
library(R6)

# Επανάληψη εφαρμογής της loop μέχρι να έχει διαλέξει ο χρήστης το
# Παρόν αρχείο R.
# Αν ο χρήστης πατήσει cancel τότε ξαναβγαίνει το browse
# Αν ο χρήστης διαλέξει άλλο αρχείο από το παρόν τότε ξανάβγαίνει το browse
# Μόλις ο χρήστης διαλέξει το xlsx αρχείο τότε επιστρέφεται το path του αρχείου από την παρούσα μέθοδο
read_input = function() {
	repeat {
		# Prompt the user to select a file
		cat("Παρακαλώ διαλέξτε ένα xlsx αρχείο:\n")
		xlsx_path = tclvalue(tkgetOpenFile(title = "Επέλεξε ένα .xlsx αρχείο που περιέχει τα μορφοποιημένα data"))

		# Ελέγχω αν ο χρήστης πάτησε το άκυρο ή αν ο χρήστης πάτησε το X ή αν το extension του αρχείου δεν είναι xlsx
		if (xlsx_path != "" && tools::file_ext(xlsx_path) == "xlsx") {
			# Επιλογή έγκυρου αρχείου
			break
		} else {
			cat("Πρέπει να διαλέξεις ένα αρχείο. Προσπάθεισε ξανά\n")
		}
	}

	# Κάνω το Parent directory να είναι το path του xlsx αρχείου από
	# το οποίο διαβάζω τα δεδομένα
	setwd(dirname(xlsx_path))

	return(xlsx_path)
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
	# Επιστρέφουμε τις τιμές και τη σύνοψη της μεταβλητής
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

# interactively 1. Ανοίγω το παρόν αρχείο script_ΜΠΙΛΗΣ.r από την R-base 2. Διαλέγω όλον τον κώδικα, δεξί κλικ πάνω στον κώδικα και διαλέγω από το μενού που βγαίνει "Run line or Selection"
# από command prompt: Rscript.exe script_ΜΠΙΛΗΣ.r
#
# Επίσης με τη συγκεκριμένη εντολή αναθέτω και το Parent directory να
# είναι αυτό από το οποίο διάβασα το xlsx αρχείο μου
#
xlsx_path = read_input()

# Διαγραφή των παλιών rds files
if (file.exists("DATA1.rds")) {
	removed = file.remove("DATA1.rds")
}

if (file.exists("DATA2.rds")) {
	removed = file.remove("DATA2.rds")
}

# Διάβασμα του xlsx σε Data Frame
# TODO recognize type of each column using xlsx library automatically
DATA1 = read.xlsx(xlsx_path, sheetIndex=1, colClasses = c("numeric", "character", "character", "numeric", "numeric", "character", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric"))

# Η έξοδοες του προγράμματος πηγαίνει τόσο στο παρακάτω αρχείο όσο και στην κονσόλα (split = TRUE)
sink("output.txt", split = TRUE)

# Μετατροπή των κατηγορικών μεταβλητών σε factors
# TODO μετατροπή σε factors αυτόματα
DATA1$STARS = as.factor(DATA1$STARS)
DATA1$REGION = as.factor(DATA1$REGION)
DATA1$OPERATION = as.factor(DATA1$OPERATION)
DATA1$CHAIN = as.factor(DATA1$CHAIN)
DATA1$HOTELEMPLOYEES01 = as.factor(DATA1$HOTELEMPLOYEES01)
DATA1$BOOKINGOTA = as.factor(DATA1$BOOKINGOTA)

print("Το αρχείο εισήχθηκε επιτυχώς")

print("Θέμα 1α")
# Θέμα 1α
# Περιγραφή των μεταβλητών κάθε αντικειμένου και των τύπων αυτών των μεταβλητών
# Καθώς και υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
str(DATA1)

# Υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
head(DATA1)

# Η συνάρτηση summary() υπολογίζει αυτόματα τις παρακάτω περιγραφικές στατιστικές για το διάνυσμα:
#  -> Min: Η ελάχιστη τιμή (το μικρότερο στοιχείο του διανύσματος).
#  -> 1st Qu: Η τιμή του 1ου τεταρτημορίου (25ο ποσοστημόριο).
#  -> Median: Η διάμεσος (η τιμή στη μέση του διανύσματος όταν αυτό ταξινομηθεί).
#  -> 3rd Qu: Η τιμή του 3ου τεταρτημορίου (75ο ποσοστημόριο).
#  -> Max: Η μέγιστη τιμή (το μεγαλύτερο στοιχείο του διανύσματος).
summary(DATA1)
print_all_summaries_per_column(DATA1)

# Εκτυπώνει για κάθε μεταβλητή του DATA1 τις μοναδικές τιμές που αυτή μπορεί να πάρει
# Κατ' ουσίαν τυπώνει το πεδί ορισμού κάθε μεταβλητής του DATA1
print_all_unique_values_per_column(DATA1)

# Save datafrane in an RDS file for backup
saveRDS(DATA1, "DATA1.rds")

# Δημιουργία deep copy του DATA1 σε DATA2
DATA2 = readRDS("DATA1.rds")

	calculate_all_basic_stats = function(data) {
		# Συνολικός Αριθμός παρατηρήσεων της μεταβλητής column_name
		total_count = nrow(data)

		# Αρχικοποίηση στατιστικών
		fivenum = list()
		sample_sd = list()
		pop_sd = list()
		sample_CV = list()
		pop_CV = list()
		means = list()

		# Παίρνω τα ονόματα των στηλών από το data frame Προκειμένου να κάνω loop παρακάτω
		columns = names(data)
		for (column in columns) {
			if (class(data[[column]]) == "numeric") {
				# Υπολογισμός μέσου όρου
				means[[column]] = mean(data[[column]], na.rm = TRUE)

				# Υπολογισμός των ποσοστημορίων
				fivenum[[column]] = fivenum(data[[column]], na.rm = TRUE)

				# Υπολογισμός της δειγματικής τυπικής απόκλισης
				sample_sd[[column]] = sd(data[[column]], na.rm = TRUE)

				# Υπολογισμός της πληθυσμιακής τυπικής απόκλισης
				pop_sd[[column]] = sd(data[[column]]*((total_count-1)/total_count), na.rm = TRUE)

				# Υπολογισμός της δειγματικής μεταβλητότητας
				sample_CV[[column]] = CoefVar(data[[column]], weights = NULL, unbiased = TRUE, na.rm = TRUE)

				# Υπολογισμός της πληθυσμιακής μεταβλητότητας
				pop_CV[[column]] = CoefVar(data[[column]], weights = NULL, unbiased = FALSE, na.rm = TRUE)

			}
		}
		return(list(means = means, fivenum = fivenum, sample_sd = sample_sd, pop_sd = pop_sd, sample_CV = sample_CV, pop_CV = pop_CV))
	}

	# Για κάθε κολόνα εκτυπώνω το συγκεκριμένο τύπο από plots που περιγράφεται από τη μεταβλητή plot_type
	# Τα plots τυπώνονται ανά figure με 2 γραμμές και 3 στήλες και αποθηκεύονται σε εικόνες PNG με όνομα που βασίζεται στον τύπο του Plot και έναν αύξων αριθμό
	do_specific_plot_for_every_column = function(data, column_names, plot_type, all_stats, num_of_buckets, num_figs_row, num_figs_col) {
		counter = 0
		num_new_plots = 0
		# hist για αριθμητικές τιμές
		# Κάθε παράθυρο περιέχει 2 γραμμές and 3 κολόνες από ιστογράμματα για αριθμητικές τιμές
		for(column_name in column_names) {
			if (class(data[[column_name]]) == "numeric") {
				if (counter == 0 || counter == 6) {
					counter = 0
					if (num_new_plots > 0) {
						# Close the device to save the plot
						# dev.off()

						# Close the plot window
						# graphics.off()
					}

					num_new_plots = num_new_plots + 1

					# Δημιουργία νέου παραθύρου για plots
					dev.new()

					# Divide plotting area into 2 rows and 3 columns
					par(mfrow = c(num_figs_row, num_figs_col))

					# Open the PNG device and specify the file path
					# png(paste(plot_type, "_", num_new_plots, ".png"), width = 1600, height = 900)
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

		if (num_new_plots > 0) {
			# TODO Close the device to save the plot
			# dev.off()

			# TODO Close the plot window
			# graphics.off()
		}
	}

useful_plots = function(data, all_stats, num_of_buckets) {

		# Βρίσκω τα ονόματα από τις κολόνες του data frame
		column_names = names(data)

		do_specific_plot_for_every_column(data, column_names, 'boxplot', all_stats, num_of_buckets, 2, 3)
		do_specific_plot_for_every_column(data, column_names, 'hist_density', all_stats, num_of_buckets, 2, 3)
	}

	print_statistics_for_all_columns = function(all_stats, column_names) {
		for(column_name in column_names) {
			if (column_name %in% names(all_stats[['fivenum']])) {
				cat('---------------------------------------\n')
				cat(paste('    ', 'Basic Statistics ', column_name, '\n'))
				cat('---------------------------------------\n')

				print(paste('Ελάχιστο: ', all_stats[['fivenum']][[column_name]][1]))
				print(paste('1o Ποσοστημόριο: ', all_stats[['fivenum']][[column_name]][2]))
				print(paste('Διάμεσος: ', all_stats[['fivenum']][[column_name]][3]))
				print(paste('3ο Ποσοστημόριο: ', all_stats[['fivenum']][[column_name]][4]))
				print(paste('Μέγιστο: ', all_stats[['fivenum']][[column_name]][5]))
				cat('\n')
				cat('\n')
				print(paste('Μέσος όρος: ', all_stats[['means']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Δειγματική Τυπική Απόκλιση: ', all_stats[['sample_sd']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Πληθυσμιακή Τυπική Απόκλιση: ', all_stats[['pop_sd']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Δειγματική Μεταβλητότητα: ', all_stats[['sample_CV']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Πληθυσμιακή Μεταβλητότητα: ', all_stats[['pop_CV']][[column_name]]))

				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
			}

		}

	}

# Αρχικοποίηση μεταβλητών για with που ακολουθεί
all_stats = NULL

	# Υπολογισμός διάφορων στατιστικών πάνω στο DATA2
	all_stats = calculate_all_basic_stats(DATA2)
	print_statistics_for_all_columns(all_stats, names(DATA2))

	# Χρήσιμα Διαγράμματα για κάθε μεταβλητή
	# num_of_buckets TODO ΚΑΡΦΩΤΉ ΤΙΜΉ
	num_of_buckets = 10
	useful_plots(DATA2, all_stats, num_of_buckets)




	# ΩΣ ΕΔΩ



print("Θέμα 1β")
# Θέμα 1β
# Δημιουργούμε ένα καινούριο factor όπου αν βρούμε από τη μεταβλητή REGION τιμή για την ηπειρώτική
# Ελλάδα, τότε επιστρέφουμε το λεκτικό "ΗΠΕΙΡΩΤΙΚΗ" αλλιώς εμφανίζει το λεκτικό "ΝΗΣΙΩΤΙΚΗ"
DATA2$REGION_TWO = as.factor(ifelse(DATA2$REGION %in% c("ATTIKI", "CENTRAL MACEDONIA", "PELOPONNESE", "EAST MACEDONIA THRACE", "THESSALY", "WEST GREECE", "IPEIROS", "CENTRAL GREECE", "WEST MACEDONIA"), "ΗΠΕΙΡΩΤΙΚΗ", "ΝΗΣΙΩΤΙΚΗ"))
str(DATA2)

print_variable_unique_values_and_summary(DATA2$REGION_TWO, 'REGION_TWO')


print("Θέμα 1γ")
# θέμα 1γ
# Βρίσκουμε την ενδιάμεση τιμή για κάθε σύνολο δεδομένων της μεταβλητής TURNOVER2023
# όπου το αστέρι είναι 1,2,3,4,5
# Άρα στο σύνολο είναι πέντε ενδιάμεσες τιμές, μια για κάθε σύνολο δεδομένων της μεταβλητής 
# TURNOVER2023 όπου έχει την αντίστοιχη τιμή αστεριού
median_turnover_stars1 = median(DATA2$TURNOVER2023[DATA2$STARS == 1], na.rm = TRUE)
median_turnover_stars2 = median(DATA2$TURNOVER2023[DATA2$STARS == 2], na.rm = TRUE)
median_turnover_stars3 = median(DATA2$TURNOVER2023[DATA2$STARS == 3], na.rm = TRUE)
median_turnover_stars4 = median(DATA2$TURNOVER2023[DATA2$STARS == 4], na.rm = TRUE)
median_turnover_stars5 = median(DATA2$TURNOVER2023[DATA2$STARS == 5], na.rm = TRUE)

# Αν ο ετήσιος τζίρος είναι μικρότερος από 1000 και δεν είναι ΝΑ τότε πολλαπλασιάζω κάθε τιμή της αντίστοιχης στήλης TURNOVER2023 με το 1000
DATA2$TURNOVER2023 = ifelse(DATA2$TURNOVER2023 < 1000 & !is.na(DATA2$TURNOVER2023), DATA2$TURNOVER2023 * 1000, DATA2$TURNOVER2023)
# Για κάθε σύνολο ΝΑ τιμών του TURNOVER2023 όπου η κατηγορία του ξενοδοχείου είναι ενός αστέρα Θέτω τον αντίστοιχο median που υπολόγισα παραπάνω
# To ίδιο εφαρμόζω και για τα άλλα ΝΑ σύνολα τιμών του TURNOVER2023 με βάσει τις άλλες 4 τιμές κατηγορίας ξενοδοχείου
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==1, median_turnover_stars1, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==2, median_turnover_stars2, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==3, median_turnover_stars3, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==4, median_turnover_stars4, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==5, median_turnover_stars5, DATA2$TURNOVER2023)

print_variable_unique_values_and_summary(DATA2$TURNOVER2023, 'TURNOVER2023')

print("Θέμα 1δ")
# θέμα 1δ
# Αριθμός NA ανά στήλη: nas_per_column είναι ένας πίνακας που δείχνει πόσα NA υπάρχουν σε κάθε στήλη του DATA2
nas_per_column = colSums(is.na(DATA2))

# Παίρνουμε μόνο εκκείνες της μεταβλητές που έχουν minimum 10 NAs
columns=which(nas_per_column >= 10)
print(columns)

counter = 1
for(num in columns) {
	column_name = names(columns)[counter]
	# Εφαρμόζεται μόνο για τις ποσοτικές μεταβλητές
	if (class(DATA2[[column_name]]) == "numeric") {
		# Βρίσκουμε την ενδιάμεση τιμή για κάθε σύνολο δεδομένων της μεταβλητής column_name της current επανάληψης (iteration of the for loop)
		# όπου το αστέρι είναι 1,2,3,4,5
		# Άρα στο σύνολο είναι πέντε ενδιάμεσες τιμές, μια για κάθε σύνολο δεδομένων της μεταβλητής 
		# column_name όπου έχει την αντίστοιχη τιμή αστεριού
		median_column_stars1 = median(DATA2[[column_name]][DATA2$STARS == 1], na.rm = TRUE)
		median_column_stars2 = median(DATA2[[column_name]][DATA2$STARS == 2], na.rm = TRUE)
		median_column_stars3 = median(DATA2[[column_name]][DATA2$STARS == 3], na.rm = TRUE)
		median_column_stars4 = median(DATA2[[column_name]][DATA2$STARS == 4], na.rm = TRUE)
		median_column_stars5 = median(DATA2[[column_name]][DATA2$STARS == 5], na.rm = TRUE)
	
		# DATA2[[column_name]] = ifelse(DATA2[[column_name]] < 1000 & !is.na(DATA2[[column_name]]), DATA2[[column_name]] * 1000, DATA2[[column_name]])

		DATA2[[column_name]] = ifelse(is.na(DATA2[[column_name]]) & DATA2$STARS==1, median_column_stars1, DATA2[[column_name]])

		DATA2[[column_name]] = ifelse(is.na(DATA2[[column_name]]) & DATA2$STARS==2, median_column_stars2, DATA2[[column_name]])

		DATA2[[column_name]] = ifelse(is.na(DATA2[[column_name]]) & DATA2$STARS==3, median_column_stars3, DATA2[[column_name]])

		DATA2[[column_name]] = ifelse(is.na(DATA2[[column_name]]) & DATA2$STARS==4, median_column_stars4, DATA2[[column_name]])

		DATA2[[column_name]] = ifelse(is.na(DATA2[[column_name]]) & DATA2$STARS==5, median_column_stars5, DATA2[[column_name]])
	}
	counter = counter + 1
}


# Save datafrane in an RDS file for backup
saveRDS(DATA2, "DATA2.rds")

# Διάβασμα αρχείου δεδομένων RDS όπου είναι αποθηκευμένο το DATA2
DATA2 = readRDS("DATA2.rds")

attach(DATA2)
# with(DATA2, {

	str(DATA2)
	head(DATA2)

	print_all_summaries_per_column(DATA2)

	# Εκτυπώνει για κάθε μεταβλητή του DATA2 τις μοναδικές τιμές που αυτή μπορεί να πάρει
	# Κατ' ουσίαν τυπώνει το πεδί ορισμού κάθε μεταβλητής του DATA2
	print_all_unique_values_per_column(DATA2)

	# Αρχικοποίηση μεταβλητών για with που ακολουθεί
	all_stats = NULL

	# Υπολογισμός διάφορων στατιστικών πάνω στο DATA2
	all_stats = calculate_all_basic_stats(DATA2)
	print_statistics_for_all_columns(all_stats, names(DATA2))

	# Χρήσιμα Διαγράμματα για κάθε μεταβλητή
	# num_of_buckets TODO ΚΑΡΦΩΤΉ ΤΙΜΉ
	num_of_buckets = 10
	useful_plots(DATA2, all_stats, num_of_buckets)

	#
	# Υπολογισμός των διαστημάτων εμπιστοσύνης ανά δοθείσα μέθοδο βάσει των Δυωνιμικών Αναλογιών των τιμών της μεταβλητής
	#
	# Παράμετροι:
	#
	# default τιμή για το συντελεστή εμπιστοσύνης 0.95
	# default τιμή μια λίστα με όλες τις τιμές των μεθόδων που ζητείται από το ερώτημα 2α
	# data είναι το data frame
	# column_name είναι το όνομα της μεταβλητής για την οποία θέλουμε να υπολογίσουμε τα διαστήματα εμπιστοσύνης των Δυωνιμικών αναλογιών των τιμών της μεταβλητής
	#
	# Επιστρέφει μια λίστα που αποτελείται από λίστα με κάθε αντικείμενο να είναι ένα vector από 3 συνιστώσες:
	# Συντελεστή Εμπιστοσύνης, το Κάτω Όριο του Διαστήματος Εμπιστοσύνης και το Άνω Όριο του Διαστήματος Εμπιστοσύνης
	#
	calculate_cis_binom = function(data, column_name, conf_level = 0.95, method_to_use = c("wald", "wilson", "agresti-coull", "jeffreys", "pratt")) {
	
		# Εντοπισμός των μοναδικών τιμών της δωθείσης μεταβλητής column_name
		unique_column_values = unique(data[[column_name]])
	
		# Αρχικοποίηση Λίστας Διαστημάτων Εμπιστοσύνης
		cis = list()
	
		# Συνολικός Αριθμός παρατηρήσεων της μεταβλητής column_name
		total_count = nrow(data)
	
		# Για κάθε μοναδική τιμή της δοθείσης μεταβλητής column_name
		for (val in unique_column_values) {
	
			# α. Υπολογισμός του πλήθους των παρατηρήσεων της μεταβλητής με τιμή val
			val_count = sum(data[[column_name]] == val)
	
			# β. Υπολογισμών και Αποθήκευση των διαστημάτων εμπιστοσύνης για όλες τις 5 δοθείσες μεθόδους του θέματος 2α
			cis[[val]] = BinomCI(x = val_count, n = total_count, conf_level, method = method_to_use)
		}
		
		return(cis)
	}

	print("Θέμα 2α")
	# θέμα 2α
	print(calculate_cis_binom(DATA2, 'REGION_TWO'))

	print("Θέμα 2γ")
	# θέμα 2γ
	dev.new()
	par(mfrow = c(1, 2))
	PlotQQ(which(DATA2$REGION_TWO == 'ΗΠΕΙΡΩΤΙΚΗ'), main = "Έλεγχος Κανονικότητας για Ηπειρωτικές Περιοχές")
	PlotQQ(which(DATA2$REGION_TWO == 'ΝΗΣΙΩΤΙΚΗ'), main = "Έλεγχος Κανονικότητας για Νησιωτικές Περιοχές")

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

	print("Θέμα 3α")
	# Θέμα 3α
	# Κρατάω μόνο τις κολόνες που έχουν πάνω από 1 μοναδικές τιμές
	DATA2_filtered = DATA2[, sapply(DATA2, function(x) length(unique(na.omit(x))) > 1)]

	# Αρχικό πλήρες μοντέλο (χρήση όλων των μεταβλητών)
	full_model = lm(TURNOVER2023 ~ ., data = DATA2_filtered)

	# Αρχικό ελάχιστο μοντέλο (χρήση μόνο του σταθερού όρου β0)
	null_model = lm(TURNOVER2023 ~ 1, data = DATA2_filtered)

	# Forward Stepwise Selection
	forward_model = step(null_model, 
                      	scope = list(lower = null_model, upper = full_model), 
                      	direction = "forward", 
                      	trace = FALSE) # Ενεργοποίηση εκτύπωσης βημάτων

	# Backward Stepwise Selection
	backward_model = step(full_model, 
                       direction = "backward", 
                       trace = FALSE) # Ενεργοποίηση εκτύπωσης βημάτων

	# Έλεγχος των σημαντικών μεταβλητών (p-value < 0.05)
	# Αποθήκευση των τιμών p
	p_values = summary(backward_model)$coefficients[, 4] # 4η στήλη: p-values

	# Επιλογή μεταβλητών με p-value <= 0.05
	significant_vars = names(p_values[p_values <= 0.05])

	# Ανακατασκευή του μοντέλου με τις σημαντικές μεταβλητές
	formula = as.formula(paste("TURNOVER2023 ~", paste(significant_vars, collapse = " + ")))
	reduced_model = lm(formula, data = DATA2_filtered)

	# Προβολή των αποτελεσμάτων του forward μοντέλου
	cat('\n')
	cat('\n')
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Μοντέλο Παλινδρόμησης forward βήμα\n'))
	cat('---------------------------------------------------------------------------------------\n')
	print(summary(forward_model))
	cat('\n')
	cat('\n')

	# Προβολή των αποτελεσμάτων του backward μοντέλου
	cat('\n')
	cat('\n')
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Μοντέλο Παλινδρόμησης backward βήμα\n'))
	cat('---------------------------------------------------------------------------------------\n')
	print(summary(backward_model))
	cat('\n')
	cat('\n')

	# Σύνοψη του τελικού μοντέλου
	cat('\n')
	cat('\n')
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Μοντέλο Παλινδρόμησης reduced_model\n'))
	cat('---------------------------------------------------------------------------------------\n')
	print(summary(reduced_model))
	cat('\n')
	cat('\n')

	print("Θέμα 3β")
	# Θέμα 3β

	# Τελική αξιολόγηση του forward model
	dev.new()
	par(mfrow = c(2, 2)) # Διαγνωστικά διαγράμματα
	plot(forward_model, main="forward_model")

	# Τελική αξιολόγηση του backward model
	dev.new()
	par(mfrow = c(2, 2)) # Διαγνωστικά διαγράμματα
	plot(backward_model, main="backward_model")

	# Τελική αξιολόγηση του reduced_model
	dev.new()
	par(mfrow = c(2, 2)) # Διαγνωστικά διαγράμματα
	plot(reduced_model, main="reduced_model")

	# Έλεγχος Durbin-Watson : Ανεξαρτησία των Υπολοίπων
	print(dwtest(reduced_model))

	# Απουσία Πολυσυγγραμμικότητας : Οι ανεξάρτητες μεταβλητές δεν πρέπει να συσχετίζονται υπερβολικά μεταξύ τους.
	cat('\n')
	cat('\n')
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Μοντέλο Παλινδρόμησης Απουσία Πολυσυγγραμμικότητας\n'))
	cat('---------------------------------------------------------------------------------------\n')
	print(vif(reduced_model))
	cat('\n')
	cat('\n')

	# Βελτίωση: Παίρνω για κάθε μεταβλητή (εξαρτημένη ή ανεξάρτητη) όλους τους συνδυασμούς εφαρμογής ή μη της συνάρτησης log.
	# Εφόσον έχω μια εξαρτημένη(TURNOVER2023) και 4 ανεξάρτητες (significant_vars),
	# οι συνδυασμοί συνολικά είναι 2^5 = 32. Εξού και τα παρακάτω μοντέλα παλινδρόμησης
	a = 1.00001
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, FALSE))
	reduced_model_log1 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, TRUE))
	reduced_model_log2 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, FALSE))
	reduced_model_log3 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, TRUE))
	reduced_model_log4 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, FALSE))
	reduced_model_log5 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, TRUE))
	reduced_model_log6 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, FALSE))
	reduced_model_log7 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, TRUE))
	reduced_model_log8 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, FALSE))
	reduced_model_log9 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, TRUE))
	reduced_model_log10 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, FALSE))
	reduced_model_log11 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, TRUE))
	reduced_model_log12 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, FALSE))
	reduced_model_log13 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, FALSE))
	reduced_model_log14 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, TRUE))
	reduced_model_log15 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, TRUE))
	reduced_model_log16 = lm(log(DATA2_filtered_new$TURNOVER2023) ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, FALSE))
	reduced_model_log17 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, FALSE, TRUE))
	reduced_model_log18 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, FALSE))
	reduced_model_log19 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, FALSE, TRUE, TRUE))
	reduced_model_log20 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, FALSE))
	reduced_model_log21 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, FALSE, TRUE))
	reduced_model_log22 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, FALSE))
	reduced_model_log23 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(FALSE, TRUE, TRUE, TRUE))
	reduced_model_log24 = lm(DATA2_filtered_new$TURNOVER2023 ~ DATA2_filtered_new$ROOMS + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, FALSE))
	reduced_model_log25 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, FALSE, TRUE))
	reduced_model_log26 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, FALSE))
	reduced_model_log27 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, FALSE, TRUE, TRUE))
	reduced_model_log28 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + DATA2_filtered_new$ARR1023 + log(DATA2_filtered_new$OR1023) + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, FALSE))
	reduced_model_log29 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, FALSE))
	reduced_model_log30 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + log(DATA2_filtered_new$OR1023) + DATA2_filtered_new$EMPLOYEES0823, data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, FALSE, TRUE))
	reduced_model_log31 = lm(DATA2_filtered_new$TURNOVER2023 ~ log(DATA2_filtered_new$ROOMS) + log(DATA2_filtered_new$ARR1023) + DATA2_filtered_new$OR1023 + log(DATA2_filtered_new$EMPLOYEES0823), data = DATA2_filtered_new)
	DATA2_filtered_new = replace_zero_or_negative_values_with(DATA2_filtered, 'TURNOVER2023', significant_vars, a, apply_log_on_dependent=FALSE, apply_log_on_significant_vars = list(TRUE, TRUE, TRUE, TRUE))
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
	cat('    R squared διαφόρων μοντέλων παλινδρόμησης    \n')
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
	cat('    ANOVA διαφόρων μοντέλων παλινδρόμησης         \n')
	cat('--------------------------------------------------\n')
	cat('\n')
	cat('\n')
	print(anova(reduced_model_log1, reduced_model_log2, reduced_model_log3, reduced_model_log4, reduced_model_log5, reduced_model_log6, reduced_model_log7, reduced_model_log8, reduced_model_log9, reduced_model_log10, reduced_model_log11, reduced_model_log12, reduced_model_log13, reduced_model_log14, reduced_model_log15, reduced_model_log16, reduced_model_log17, reduced_model_log18, reduced_model_log19, reduced_model_log20, reduced_model_log21, reduced_model_log22, reduced_model_log23, reduced_model_log24, reduced_model_log25, reduced_model_log26, reduced_model_log27, reduced_model_log28, reduced_model_log29, reduced_model_log30, reduced_model_log31, reduced_model_log32, test = "Chisq"))

	print("Θέμα 3γ")
	# Θέμα 3γ
	# Αξιολόγηση και επιλογή του reduced_model_log10
	dev.new()
	par(mfrow = c(2, 2)) # Διαγνωστικά διαγράμματα
	plot(reduced_model_log10, main="reduced_model_log10")

	# Προβολή των αποτελεσμάτων του reduced_model_log10 μοντέλου
	cat('\n')
	cat('\n')
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Μοντέλο Παλινδρόμησης reduced_model_log10\n'))
	cat('---------------------------------------------------------------------------------------\n')
	print(summary(reduced_model_log10))
	cat('\n')
	cat('\n')

	print("Θέμα 4")
	#θέμα 4

	print("Θέμα 4α")	
	#θέμα 4α
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Σύγκριση μέσης τιμή διάθεσης δίκλινου δωματίου τον Μάιο με Λειτουργία ξενοδοχείου\n'))
	cat('---------------------------------------------------------------------------------------\n')

	# Δημιουργία νέου παραθύρου για plots
	dev.new()
	boxplot(DATA2$ARR0523 ~ DATA2$OPERATION, # draw boxplots by group
		ylab= names(DATA2$ARR0523), # rename y-axis with variable's name
		xlab= "OPERATION", main = 'ARR0523'
	)

	cat('--------------\n')
	cat('ARR0523 - OPERATION Πίνακας ANOVA\n')
	cat('--------------\n')
	flipper_ANOVA = aov(DATA2$ARR0523 ~ DATA2$OPERATION, data = DATA2)
	print(flipper_ANOVA)
	# Η διακύμανση λόγω του τύπου λειτουργίας είναι μικρή σε σχέση με την υπολειμματική διακύμανση, κάτι που ενισχύει την παραπάνω ανάλυση.

	dev.new()
	par(mfrow= c(1, 2))
	hist(flipper_ANOVA$residuals)
	qqplot(rnorm(length(flipper_ANOVA$residuals)), flipper_ANOVA$residuals)
	cat('--------------\n')
	cat('ARR0523 - OPERATION shappiro test - Έλεγχος Κανονικότητας\n')
	cat('--------------\n')
	cat('\n')
	cat('\n')
	print(shapiro.test(flipper_ANOVA$residuals))
	cat('\n')
	cat('\n')
	# Ο W-στατιστικός είναι 0.72877 και η p-τιμή είναι πολύ μικρότερη από το 2.2e-16.
	# Αυτό υποδηλώνει ότι τα υπολείμματα δεν ακολουθούν κανονική κατανομή, καθώς η p-τιμή είναι εξαιρετικά μικρή, και επομένως απορρίπτουμε την υπόθεση κανονικότητας.
	# Τα υπολείμματα δεν ακολουθούν κανονική κατανομή, πράγμα που σημαίνει ότι τα αποτελέσματα της ANOVA ενδέχεται να είναι λιγότερο αξιόπιστα, καθώς η κανονικότητα είναι μια βασική προϋπόθεση για τη χρήση αυτής της ανάλυσης.

	cat('--------------\n')
	cat('ARR0523 - OPERATION Levene Test - Έλεγχος Ομοιογένειας Διακυμάνσεων\n')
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

	print("Θέμα 4β")
	#θέμα 4β
	cat('--------------------------------------------------------------------------------\n')
	cat('Σύγκριση μέσης τιμή διάθεσης δίκλινου δωματίου τον Μάιο με Κατηγορία ξενοδοχείου\n')
	cat('--------------------------------------------------------------------------------\n')
	
	# Δημιουργία νέου παραθύρου για plots
	dev.new()

	boxplot(DATA2$ARR0523 ~ DATA2$STARS, # draw boxplots by group
		ylab= names(DATA2$ARR0523), # rename y-axis with variable's name
		xlab= "STARS", main = 'ARR0523'
	)

	cat('\n')
	cat('\n')
	cat('--------------\n')
	cat('ARR0523 - STARS Πίνακας ANOVA\n')
	cat('--------------\n')
	flipper_ANOVA = aov(DATA2$ARR0523 ~ DATA2$STARS, data = DATA2)
	print(flipper_ANOVA)
	cat('\n')
	cat('\n')

	# Δημιουργία νέου παραθύρου για plots
	dev.new()
	# Divide plotting area into 1 rows and 2 columns
	par(mfrow = c(1, 2))

	cat('\n')
	cat('\n')
	hist(flipper_ANOVA$residuals, main="STARS")
	qqplot(rnorm(length(flipper_ANOVA$residuals)), flipper_ANOVA$residuals, main="STARS")
	cat('--------------\n')
	cat('ARR0523 - STARS shappiro test - Έλεγχος Κανονικότητας\n')
	cat('--------------\n')
	cat('\n')
	cat('\n')
	print(shapiro.test(flipper_ANOVA$residuals))
	cat('\n')
	cat('\n')

	cat('--------------\n')
	cat('ARR0523 - STARS Levene Test - Έλεγχος Ομοιογένειας Διακυμάνσεων\n')
	cat('--------------\n')
	cat('\n')
	cat('\n')
	print(LeveneTest(DATA2$ARR0523 ~ DATA2$STARS))
	cat('\n')
	cat('\n')

	dev.new()
	cat('\n')
	cat('\n')
	cat('--------------\n')
	cat('ARR0523 - STARS TukeyHSD\n')
	cat('--------------\n')
	print(TukeyHSD(flipper_ANOVA))
	plot(TukeyHSD(flipper_ANOVA))
	cat('\n')
	cat('\n')

# })

# Επαναφορά όλων των Warnings
options(warn = 0)
sink()

