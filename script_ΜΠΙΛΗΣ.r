# Version where following runs R version 4.2.0 (2022-04-22 ucrt)

# Καθάρισμα της μνήμης του workspace
rm(list = ls())

# TODO Βάλε βιβλιογραφία

# Παίρνω από τις μεταβλητές περιβάλλοντος την JAVA_HOME για να ελέγξω
# αν υπάρχει ήδη. Αν όντως υπάρχει ήδη τότε δε την εισάγω. Αν δεν υπάρχει
# πρέπει να την εισάγω
JAVA_PATH_DEF <- Sys.getenv("JAVA_HOME")

if (JAVA_PATH_DEF == "") {
	# TODO
	JAVA_PATH_DEF = "C:\\Program Files\\Java\\jre1.8.0_431"

	# Set the JAVA_HOME environment variable
	Sys.setenv(JAVA_HOME = JAVA_PATH_DEF)  # Replace with your Java installation path

	# Append Java bin directory to PATH
	Sys.setenv(PATH = paste(Sys.getenv("PATH"), paste(JAVA_PATH_DEF, "\\bin", sep = ""), sep = ";"))

}

path_pc <- Sys.getenv("PATH")

if (grepl(JAVA_PATH_DEF, path_pc)) {
	# Append Java bin directory to PATH
	Sys.setenv(PATH = paste(Sys.getenv("PATH"), paste(JAVA_PATH_DEF, "\\bin", sep = ""), sep = ";"))
}


# Απενεργοποίηση όλων των warnings (κυρίως επειδή βγαίνουν από τα import με την εντολή library)
options(warn = -1)

# Remove Files
if (file.exists("DATA1.rds")) {
	removed = file.remove("DATA1.rds")
}

if (file.exists("DATA2.rds")) {
	removed = file.remove("DATA2.rds")
} 

# Εγκατάσταση του πακέτου xlsx και του DescTools
if (!requireNamespace("xlsx", quietly = TRUE)) {
  install.packages("xlsx", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("DescTools", quietly = TRUE)) {
  install.packages("DescTools", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("tcltk", quietly = TRUE)) {
  install.packages("tcltk", repos = "https://cran.rstudio.com/")
}

# Εισαγωγή Βιβλιοθηκών xlsx και DescTools
library(xlsx)
library(DescTools)
# Χρησιμοποιώντας την βιβλιοθήκη tcltk για παράθυρο επιλογής αρχείου με τίτλο
library(tcltk)

# Επανάληψη εφαρμογής της loop μέχρι να έχει διαλέξει ο χρήστης το 
# Παρόν αρχείο R.
# Αν ο χρήστης πατήσει cancel τότε ξαναβγαίνει το browse
# Αν ο χρήστης διαλέξει άλλο αρχείο από το παρόν τότε ξανάβγαίνει το browse
# Μόλις ο χρήστης διαλέξει το xlsx αρχείο τότε επιστρέφεται το path του αρχείου από την παρούσα μέθοδο
read_input = function() {
	repeat {
		# Prompt the user to select a file
		cat("Please select an xlsx file:\n")
		xlsx_path <- tclvalue(tkgetOpenFile(title = "Επέλεξε ένα .xlsx αρχείο που περιέχει τα μορφοποιημένα data"))

		# Check if the user canceled
		if (xlsx_path != "" && tools::file_ext(xlsx_path) == "xlsx") {
			# Valid file selected
			break
		} else {
			# User canceled, re-prompt
			cat("You must select a file. Try again.\n")
		}
	}

	# Κάνω το Parent directory να είναι το path του xlsx αρχείου από
	# το οποίο διαβάζω τα δεδομένα
	setwd(dirname(xlsx_path))
	return(xlsx_path)
}

# TODO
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

#TODO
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

# TODO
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

# Διάβασμα του xlsx σε Data Frame
DATA1 = read.xlsx(xlsx_path, sheetIndex=1, colClasses = c("numeric", "numeric", "character", "numeric", "numeric", "character", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric"))

print("Το αρχείο εισήχθηκε επιτυχώς")

# Μετατροπή των κατηγορικών μεταβλητών σε factors
DATA1$REGION = as.factor(DATA1$REGION)
DATA1$OPERATION = as.factor(DATA1$OPERATION)
DATA1$CHAIN = as.factor(DATA1$CHAIN)
DATA1$HOTELEMPLOYEES01 = as.factor(DATA1$HOTELEMPLOYEES01)
DATA1$BOOKINGOTA = as.factor(DATA1$BOOKINGOTA)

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

# Θέμα 1β
# Δημιουργούμε ένα καινούριο factor όπου αν βρούμε από τη μεταβλητή REGION τιμή για την ηπειρώτική
# Ελλάδα, τότε επιστρέφουμε το λεκτικό "Mainland" αλλιώς εμφανίζει το λεκτικό "Island"
DATA2$REGION_TWO = as.factor(ifelse(DATA2$REGION %in% c("ATTIKI", "CENTRAL MACEDONIA", "PELOPONNESE", "EAST MACEDONIA THRACE", "THESSALY", "WEST GREECE", "IPEIROS", "CENTRAL GREECE", "WEST MACEDONIA"), "Mainland", "Island"))
str(DATA2)

print_variable_unique_values_and_summary(DATA2$REGION_TWO, 'REGION_TWO')




# θέμα 1c
# Βρίσκουμε την ενδιάμεση τιμή για κάθε σύνολο δεδομένων της μεταβλητής TURNOVER2023
# όπου το αστέρι είναι 1,2,3,4,5
# Άρα στο σύνολο είναι πέντε ενδιάμεσες τιμές, μια για κάθε σύνολο δεδομένων της μεταβλητής 
# TURNOVER2023 όπου έχει την αντίστοιχη τιμή αστεριού
median_turnover_stars1 = median(DATA2$TURNOVER2023[DATA2$STARS == 1], na.rm = TRUE)
median_turnover_stars2 = median(DATA2$TURNOVER2023[DATA2$STARS == 2], na.rm = TRUE)
median_turnover_stars3 = median(DATA2$TURNOVER2023[DATA2$STARS == 3], na.rm = TRUE)
median_turnover_stars4 = median(DATA2$TURNOVER2023[DATA2$STARS == 4], na.rm = TRUE)
median_turnover_stars5 = median(DATA2$TURNOVER2023[DATA2$STARS == 5], na.rm = TRUE)

#TODO
DATA2$TURNOVER2023 = ifelse(DATA2$TURNOVER2023 < 1000 & !is.na(DATA2$TURNOVER2023), DATA2$TURNOVER2023 * 1000, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==1, median_turnover_stars1, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==2, median_turnover_stars2, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==3, median_turnover_stars3, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==4, median_turnover_stars4, DATA2$TURNOVER2023)
DATA2$TURNOVER2023 = ifelse(is.na(DATA2$TURNOVER2023) & DATA2$STARS==5, median_turnover_stars5, DATA2$TURNOVER2023)

print_variable_unique_values_and_summary(DATA2$TURNOVER2023, 'TURNOVER2023')


# θέμα 1d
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

print_all_summaries_per_column(DATA2)

# Εκτυπώνει για κάθε μεταβλητή του DATA2 τις μοναδικές τιμές που αυτή μπορεί να πάρει
# Κατ' ουσίαν τυπώνει το πεδί ορισμού κάθε μεταβλητής του DATA2
print_all_unique_values_per_column(DATA2)

# Save datafrane in an RDS file for backup
saveRDS(DATA2, "DATA2.rds")

# Καθάρισμα της μνήμης του workspace
rm(list = ls())

# Διάβασμα αρχείου δεδομένων RDS όπου είναι αποθηκευμένο το DATA2
DATA2 = readRDS("DATA2.rds")

# Αρχικοποίηση μεταβλητών για with που ακολουθεί
all_stats = NULL

# attach(DATA2)
with(DATA2, {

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

	
	# TODO
	calculate_all_basic_stats = function(data) {
		# Συνολικός Αριθμός παρατηρήσεων της μεταβλητής column_name
		total_count = nrow(data)
	
		# Αρχικοποίηση στατιστικών
		fivenum=list()
		sample_sd=list()
		pop_sd=list()
		sample_CV=list()
		pop_CV=list()
		MAD_mean=list()
		MAD_median=list()
		columns = names(data)
		for (column in columns) {
			if (class(data[[column]]) == "numeric") {
				fivenum[[column]] = fivenum(data[[column]], na.rm=TRUE)
				sample_sd[[column]] = sd(data[[column]], na.rm=TRUE)
				pop_sd[[column]] = sd(data[[column]]*((total_count-1)/total_count), na.rm=TRUE)
				sample_CV[[column]] = sd(data[[column]], na.rm=TRUE)/mean(data[[column]])
				pop_CV[[column]] = sd(data[[column]]*((total_count-1)/total_count), na.rm=TRUE)/mean(data[[column]])
				MAD_mean[[column]] = MAD(data[[column]], center=mean(data[[column]],na.rm=TRUE),na.rm=TRUE)
				MAD_median[[column]] = MAD(data[[column]], center=median(data[[column]],na.rm=TRUE),na.rm=TRUE)
			}
		}
		return(list(fivenum=fivenum, sample_sd=sample_sd, pop_sd=pop_sd, sample_CV=sample_CV, pop_CV=pop_CV, MAD_mean=MAD_mean, MAD_median=MAD_median))
	}

	# Για κάθε κολόνα εκτυπώνω το συγκεκριμένο τύπο από plots που περιγράφεται από τη μεταβλητή plot_type
	# Τα plots τυπώνονται ανά figure με 2 γραμμές και 3 στήλες και αποθηκεύονται σε εικόνες PNG με όνομα που βασίζεται στον τύπο του Plot και έναν αύξων αριθμό
	do_specific_plot_for_every_column = function(data, column_names, plot_type, all_stats) {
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
					par(mfrow = c(2, 3))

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
					hist(data[[column_name]], seq(from=min_column_value, to=max_column_value, by=(max_column_value-min_column_value)/15), prob=TRUE,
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
			# Close the device to save the plot
			# dev.off()

			# Close the plot window
			# graphics.off()
		}
	}

	useful_plots = function(data, all_stats) {

		# Βρίσκω τα ονόματα από τις κολόνες του data frame
		column_names = names(data)
		
		do_specific_plot_for_every_column(data, column_names, 'boxplot', all_stats)
		do_specific_plot_for_every_column(data, column_names, 'hist_density', all_stats)
	}
	
	#TODO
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
				print(paste('Μέση Απόκλιση από τη μέση τιμή: ', all_stats[['MAD_mean']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Μέση Απόκλιση από τη διάμεσο: ', all_stats[['MAD_median']][[column_name]]))
	
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
			}
	
		}
	
	}

	# θέμα 2a
	print(calculate_cis_binom(DATA2, 'REGION_TWO'))

	# Υπολογισμός διάφορων στατιστικών πάνω στο DATA2
	all_stats = calculate_all_basic_stats(DATA2)
	print_statistics_for_all_columns(all_stats, names(DATA2))

	# Χρήσιμα Διαγράμματα για κάθε μεταβλητή
	useful_plots(DATA2, all_stats)

	#θέμα 4
	cat('--------------------------------------------------------------------------------\n')
	cat('Σύγκριση μέσης τιμή διάθεσης δίκλινου δωματίου τον Μάιο με Κατηγορία ξενοδοχείου\n')
	cat('--------------------------------------------------------------------------------\n')
	
	# Δημιουργία νέου παραθύρου για plots
	dev.new()

	boxplot(DATA2[['ARR0523']] ~ DATA2[['STARS']], # draw boxplots by group
		ylab= names(DATA2[['ARR0523']]), # rename y-axis with variable's name
		xlab= "STARS", main = 'ARR0523'
	)

	cat('--------------\n')
	cat('var.equal=TRUE\n')
	cat('--------------\n')
	print(oneway.test(DATA2[['ARR0523']] ~ DATA2[['STARS']], var.equal=TRUE))

	cat('---------------\n')
	cat('var.equal=FALSE\n')
	cat('---------------\n')
	print(oneway.test(DATA2[['ARR0523']] ~ DATA2[['STARS']], var.equal=FALSE))
	
	
	
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Σύγκριση μέσης τιμή διάθεσης δίκλινου δωματίου τον Μάιο με Λειτουργία ξενοδοχείου\n'))
	cat('---------------------------------------------------------------------------------------\n')

	# Δημιουργία νέου παραθύρου για plots
	dev.new()
	
	boxplot(DATA2[['ARR0523']] ~ DATA2[['OPERATION']], # draw boxplots by group
		ylab= names(DATA2[['ARR0523']]), # rename y-axis with variable's name
		xlab= "OPERATION", main = 'ARR0523'
	)

	cat('--------------\n')
	cat('var.equal=TRUE\n')
	cat('--------------\n')
	print(t.test(DATA2[['ARR0523']] ~ DATA2[['OPERATION']], var.equal=TRUE))

	cat('---------------\n')
	cat('var.equal=FALSE\n')
	cat('---------------\n')
	print(t.test(DATA2[['ARR0523']] ~ DATA2[['OPERATION']], var.equal=FALSE))


})

# Επαναφορά όλων των Warnings
options(warn = 0)


