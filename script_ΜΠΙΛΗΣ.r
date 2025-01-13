# Version της R, που το παρόν πρόγραμμα τρέχει: version 4.2.0 (2022-04-22 ucrt)

# Καθάρισμα της μνήμης του workspace
rm(list = ls())

# TODO Βάλε βιβλιογραφία

# Παίρνω από τις μεταβλητές περιβάλλοντος την JAVA_HOME για να ελέγξω
# αν υπάρχει ήδη. Αν όντως υπάρχει ήδη τότε δε την εισάγω. Αν δεν υπάρχει
# πρέπει να την εισάγω
JAVA_PATH_DEF = Sys.getenv("JAVA_HOME")

if (JAVA_PATH_DEF == "") {
	# TODO
	JAVA_PATH_DEF = "C:\\Program Files\\Java\\jre1.8.0_431"

	# Αρχικοποιώ τη μεταβλητή περιβάλλοντος JAVA_HOME
	Sys.setenv(JAVA_HOME = JAVA_PATH_DEF)  # Replace with your Java installation path

	# Βάζω το bin path της JAVA_HOME στη μεταβλητή περιβάλλοντος PATH. Οι μεταβλητές περιβάλλοντος στο PATH είναι διαχωρισμένες με το ;
	Sys.setenv(PATH = paste(Sys.getenv("PATH"), paste(JAVA_PATH_DEF, "\\bin", sep = ""), sep = ";"))

}

# Διάβασμα σε μεταβλητή της μεταβλητής περιβάλλοντος PATH
path_pc = Sys.getenv("PATH")

# Ελέγχω αν η μεταβλητή περιβάλλοντος JAVA_HOME είναι ορισμένη μέσα στο PATH. ΑΝ οχι τότε την προσθέτω όπως κάναμε παραπάνω
# Βάζω το bin path της JAVA_HOME στη μεταβλητή περιβάλλοντος PATH. Οι μεταβλητές περιβάλλοντος στο PATH είναι διαχωρισμένες με το ;
if (grepl(JAVA_PATH_DEF, path_pc)) {
	# Append Java bin directory to PATH
	Sys.setenv(PATH = paste(Sys.getenv("PATH"), paste(JAVA_PATH_DEF, "\\bin", sep = ""), sep = ";"))
}


# Απενεργοποίηση όλων των warnings (κυρίως επειδή βγαίνουν από τα import με την εντολή library)
options(warn = -1)

# Διαγραφή των παλιών rds files
if (file.exists("DATA1.rds")) {
	removed = file.remove("DATA1.rds")
}

if (file.exists("DATA2.rds")) {
	removed = file.remove("DATA2.rds")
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

# Η έξοδοες του προγράμματος πηγαίνει τόσο στο παρακάτω αρχείο όσο και στην κονσόλα (split = TRUE)
sink("output.txt", split = TRUE)

# Διάβασμα του xlsx σε Data Frame
DATA1 = read.xlsx(xlsx_path, sheetIndex=1, colClasses = c("numeric", "character", "character", "numeric", "numeric", "character", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric"))

print("Το αρχείο εισήχθηκε επιτυχώς")

# Μετατροπή των κατηγορικών μεταβλητών σε factors
DATA1$STARS = as.factor(DATA1$STARS)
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

	calculate_all_basic_stats = function(data) {
		# Συνολικός Αριθμός παρατηρήσεων της μεταβλητής column_name
		total_count = nrow(data)
	
		# Αρχικοποίηση στατιστικών
		fivenum = list()
		sample_sd = list()
		pop_sd = list()
		sample_CV = list()
		pop_CV = list()
		MAD_mean = list()
		MAD_median = list()
		skews = list()
		kurtosis = list()
		ginis = list()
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

				# Υπολογισμός αποκλίσεων από το μέσο όρο
				MAD_mean[[column]] = MeanAD(data[[column]], weights = NULL, center = Mean, na.rm = TRUE)

				# Υπολογισμός αποκλίσεων από τη διάμεσο
				MAD_median[[column]] = MAD(data[[column]], weights = NULL, center = Median, na.rm = TRUE, low = FALSE, high = FALSE)

				# Υπολογισμός σκεδασιμότητας
				# method = 1: g_1 = m_3 / m_2^(3/2)
				# m_3 = κεντρική ροπή 3ης τάξης = Ε[(Χ-μ)^3]
				# method = 3: b_1 = m_3 / s^3 = g_1 ((n-1)/n)^(3/2)
				skews[[column]] = Skew(data[[column]], weights = NULL, na.rm = TRUE, method = 3)

				# Υπολογισμός κυρτότητας
				# method = 1: g_2 = (m_4 / m_2^2) - 3
				# m_2 = κεντρική ροπή 2ης τάξης = Ε[(Χ-μ)^2]
				# method = 3: b_2 = m_4 / s^4 - 3 = (g_2 + 3) (1 - 1/n)^2 - 3
				kurtosis[[column]] = Kurt(data[[column]], weights = NULL, na.rm = TRUE, method = 3)

				# Υπολογισμός συντελεστή Gini
				ginis[[column]] = Gini(data[[column]], na.rm = TRUE)

			}
		}
		return(list(means = means, fivenum = fivenum, sample_sd = sample_sd, pop_sd = pop_sd, sample_CV = sample_CV, pop_CV = pop_CV, MAD_mean = MAD_mean, MAD_median = MAD_median, skews = skews, kurtosis = kurtosis, ginis = ginis))
	}

	# Για κάθε κολόνα εκτυπώνω το συγκεκριμένο τύπο από plots που περιγράφεται από τη μεταβλητή plot_type
	# Τα plots τυπώνονται ανά figure με 2 γραμμές και 3 στήλες και αποθηκεύονται σε εικόνες PNG με όνομα που βασίζεται στον τύπο του Plot και έναν αύξων αριθμό
	do_specific_plot_for_every_column = function(data, column_names, plot_type, all_stats, num_of_buckets) {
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
			# Close the device to save the plot
			# dev.off()

			# Close the plot window
			# graphics.off()
		}
	}

	useful_plots = function(data, all_stats, num_of_buckets) {

		# Βρίσκω τα ονόματα από τις κολόνες του data frame
		column_names = names(data)
		
		do_specific_plot_for_every_column(data, column_names, 'boxplot', all_stats, num_of_buckets)
		do_specific_plot_for_every_column(data, column_names, 'hist_density', all_stats, num_of_buckets)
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
				print(paste('Μέση Απόκλιση από τη μέση τιμή: ', all_stats[['MAD_mean']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Μέση Απόκλιση από τη διάμεσο: ', all_stats[['MAD_median']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Κυρτότητα: ', all_stats[['kurtosis']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Σκεδασιμότητα: ', all_stats[['skews']][[column_name]]))
				cat('\n')
				cat('\n')
				print(paste('Συντελεστής Gini: ', all_stats[['ginis']][[column_name]]))
	
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
				cat('\n')
			}
	
		}
	
	}

	# Υπολογισμός διάφορων στατιστικών πάνω στο DATA2
	all_stats = calculate_all_basic_stats(DATA2)
	print_statistics_for_all_columns(all_stats, names(DATA2))

	# Χρήσιμα Διαγράμματα για κάθε μεταβλητή
	# num_of_buckets TODO ΚΑΡΦΩΤΉ ΤΙΜΉ
	num_of_buckets = 10
	useful_plots(DATA2, all_stats, num_of_buckets)

	# θέμα 2a
	print(calculate_cis_binom(DATA2, 'REGION_TWO'))

	# Θέμα 3α
	# Keep only columns with more than one unique level
	DATA2_filtered = DATA2[, sapply(DATA2, function(x) length(unique(na.omit(x))) > 1)]

	# Δημιουργία του μοντέλου παλινδρόμησης (OLS)
	model = lm(TURNOVER2023 ~ ., data = DATA2_filtered)

	# Προβολή των αποτελεσμάτων του μοντέλου
	summary(model)

	# Έλεγχος των σημαντικών μεταβλητών (p-value < 0.05)
	print(summary(model)$coefficients)
	significant_vars <- summary(model)$coefficients[summary(model)$coefficients[, 4] < 0.05, ]
	print("Σημαντικές μεταβλητές:")
	print(significant_vars)

	#θέμα 4
	cat('---------------------------------------------------------------------------------------\n')
	cat(paste('Σύγκριση μέσης τιμή διάθεσης δίκλινου δωματίου τον Μάιο με Λειτουργία ξενοδοχείου\n'))
	cat('---------------------------------------------------------------------------------------\n')

	# Δημιουργία νέου παραθύρου για plots
	dev.new()
	# Divide plotting area into 1 rows and 2 columns
	par(mfrow = c(1, 2))

	
	#θέμα 4α
	boxplot(DATA2$ARR0523 ~ DATA2$OPERATION, # draw boxplots by group
		ylab= names(DATA2$ARR0523), # rename y-axis with variable's name
		xlab= "OPERATION", main = 'ARR0523'
	)

	cat('--------------\n')
	cat('ARR0523 - OPERATION Πίνακας ANOVA\n')
	cat('--------------\n')
	flipper_ANOVA = aov(DATA2$ARR0523 ~ DATA2$OPERATION, data = DATA2)
	print(flipper_ANOVA)
	cat('\n')
	cat('\n')
	cat('--------------\n')
	cat('ARR0523 - OPERATION TukeyHSD\n')
	cat('--------------\n')
	print(TukeyHSD(flipper_ANOVA))
	plot(TukeyHSD(flipper_ANOVA))
	cat('\n')
	cat('\n')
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
	cat('ARR0523 - OPERATION wilcox test\n')
	cat('--------------\n')
	cat('\n')
	cat('\n')
	print(wilcox.test(DATA2$ARR0523 ~ DATA2$OPERATION))
	cat('\n')
	cat('\n')
	# The Wilcoxon rank sum test suggests that the two groups (likely SEASONAL vs. YEARROUND) do not differ significantly in terms of their distribution, as indicated by the high p-value.

	cat('--------------\n')
	cat('ARR0523 - OPERATION Levene Test - Έλεγχος Ομοιογένειας Διακυμάνσεων\n')
	cat('--------------\n')
	cat('\n')
	cat('\n')
	print(LeveneTest(DATA2$ARR0523 ~ DATA2$OPERATION))
	cat('\n')
	cat('\n')

	cat('---------------\n')
	cat('ARR0523 - OPERATION ANOVA var.equal=FALSE\n')
	cat('---------------\n')
	print(oneway.test(DATA2$ARR0523 ~ DATA2$OPERATION, var.equal=FALSE))
	cat('\n')
	cat('\n')
	# Και στις δύο περιπτώσεις, το p-value είναι μεγαλύτερο από το 0.05, οπότε δεν παρατηρείται στατιστικά σημαντική διαφορά στις μέσες τιμές.

	# Δεν εντοπίζεται στατιστικά σημαντική διαφορά στη μέση τιμή διάθεσης δίκλινου δωματίου τον Μάιο μεταξύ ξενοδοχείων εποχικής και ετήσιας λειτουργίας, καθώς όλα τα p-values είναι μεγαλύτερα από το όριο σημαντικότητας (0.05). Οι μικρές διαφορές στις μέσες τιμές (86.23 έναντι 81.10) είναι πιθανό να οφείλονται σε τυχαία διακύμανση.

	#θέμα 4β
	cat('--------------------------------------------------------------------------------\n')
	cat('Σύγκριση μέσης τιμή διάθεσης δίκλινου δωματίου τον Μάιο με Κατηγορία ξενοδοχείου\n')
	cat('--------------------------------------------------------------------------------\n')

	# Ορισμός των στοιχείων
	elements = unique(DATA2$STARS)

	# Δημιουργία όλων των συνδυασμών ανά 2
	combinations = combn(elements, 2)

	# Αποθηκεύω τους συνδυασμούς σε ένα matrix:
	combinations_matrix = t(combinations)  # Μετατροπή σε γραμμές

	conditions_combinations_matrix = matrix(ncol = 1, nrow = 0)
	for (i in 1:nrow(combinations_matrix)) {
		# Get the i-th combination and substruct it from elements in order to
		# find the set difference of elements without thw row combination we examine
		row = setdiff(elements, combinations_matrix[i, ])

		num_of_rows = length(row)
		condition = ""
		for (j in 1:num_of_rows) {
			condition = paste(condition, 'DATA2$STARS != ', row[j], ifelse(j == num_of_rows, "", " & "))
		}

		# Add the new row
		conditions_combinations_matrix = rbind(conditions_combinations_matrix, condition)
	}

	for (i in 1:nrow(conditions_combinations_matrix)) {
		data = subset(DATA2, eval(parse(text = conditions_combinations_matrix[i])))
		data$STARS = factor(data$STARS)
	}
	
	# Δημιουργία νέου παραθύρου για plots
	dev.new()
	# Divide plotting area into 1 rows and 2 columns
	par(mfrow = c(1, 2))

	boxplot(DATA2$ARR0523 ~ DATA2$STARS, # draw boxplots by group
		ylab= names(DATA2$ARR0523), # rename y-axis with variable's name
		xlab= "STARS", main = 'ARR0523'
	)

	cat('--------------\n')
	cat('ARR0523 - STARS var.equal=TRUE\n')
	cat('--------------\n')
	print(oneway.test(DATA2$ARR0523 ~ DATA2$STARS, var.equal=TRUE))
	cat('\n')
	cat('\n')

	cat('---------------\n')
	cat('ARR0523 - STARS var.equal=FALSE\n')
	cat('---------------\n')
	print(oneway.test(DATA2$ARR0523 ~ DATA2$STARS, var.equal=FALSE))
	cat('\n')
	cat('\n')

	cat('--------------\n')
	cat('ARR0523 - STARS Πίνακας ANOVA\n')
	cat('--------------\n')
	flipper_ANOVA = aov(DATA2$ARR0523 ~ DATA2$STARS, data = DATA2)
	print(flipper_ANOVA)
	cat('\n')
	cat('\n')
	cat('--------------\n')
	cat('ARR0523 - STARS TukeyHSD\n')
	cat('--------------\n')
	print(TukeyHSD(flipper_ANOVA))
	plot(TukeyHSD(flipper_ANOVA))
	cat('\n')
	cat('\n')

})

# Επαναφορά όλων των Warnings
options(warn = 0)
sink()

