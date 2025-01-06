# Version where following runs R version 4.2.0 (2022-04-22 ucrt)

# Καθάρισμα της μνήμης του workspace
rm(list = ls())

# Remove Files
if (file.exists("DATA1.rds")) {
	file.remove("DATA1.rds")
}

if (file.exists("DATA2.rds")) {
	file.remove("DATA2.rds")
} 

# Εγκατάσταση του πακέτου xlsx και του DescTools
if (!requireNamespace("xlsx", quietly = TRUE)) {
  install.packages("xlsx", repos = "https://cran.rstudio.com/")
}

if (!requireNamespace("DescTools", quietly = TRUE)) {
  install.packages("DescTools", repos = "https://cran.rstudio.com/")
}

# Εισαγωγή Βιβλιοθηκών xlsx και DescTools
library(xlsx)
library(DescTools)

read_input = function() {
	if( interactive() ) {
		# TODO
		return("C:\\Users\\Bilis\\Desktop\\metaptixiako-oikonomika\\script_ΜΠΙΛΗΣ.r")
	} else {
		return(commandArgs(trailingOnly = FALSE))
	}
}

# https://stackoverflow.com/questions/47044068/get-the-path-of-current-script
# Ορισμός του Path ώστε να παίρνουμε αυτό με βάσει το αρχείο που τρέχουμε
current_file_dir = function(args) {

	# Βρίσκω το argument που έχω δώσει στην είσοδο το οποίο ξεκινά με --file
	if (interactive()) {
		file_arg = args
	} else {
		file_arg = grep("^--file=", args, value = TRUE)
	}

	# Επιστρέφω το αποτέλεσμα
	if(length(file_arg) > 0) {
		if (dirname(file_arg) == ".") {
			return(getwd())
		} else {
			if (interactive()) {
				index = 1
			} else {
				index = 8
			}
			return(dirname(substr(file_arg, index, nchar(file_arg))))
		}
	} else {
		stop("Δεν υπάρχει η παράμετρος ", file_arg, " στην είσοδο του Rscript.exe <param1> <param2> <param3>")
		exit()
	}
}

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

print_statistics_for_all_columns = function(all_stats, column_names) {
	for(column_name in column_names) {
		cat('---------------------------------------\n')
		cat(paste('    ', 'Basic Statistics ', column_name, '\n'))
		cat('---------------------------------------\n')

		print(all_stats[['fivenum']][[column_name]])
		cat('\n')
		cat('\n')
		print(all_stats[['sample_sd']][[column_name]])
		cat('\n')
		cat('\n')
		print(all_stats[['pop_sd']][[column_name]])
		cat('\n')
		cat('\n')
		print(all_stats[['sample_CV']][[column_name]])
		cat('\n')
		cat('\n')
		print(all_stats[['pop_CV']][[column_name]])
		cat('\n')
		cat('\n')
		print(all_stats[['MAD_mean']][[column_name]])
		cat('\n')
		cat('\n')
		print(all_stats[['MAD_median']][[column_name]])

		cat('\n')
		cat('\n')
		cat('\n')
		cat('\n')
		cat('\n')
		cat('\n')

	}
	cat('xaxa\n')
	cat('xaxa\n')
	cat('xaxa\n')

}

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

# Παίρνω όλα τα arguments που έχω δώσει στην είσοδο όταν εκτέλεσα
# Rscript.exe <param1> <param2> <param3> (συμπεριλαμβανομένου του script name)
args = read_input()

# Αρχικοποιώ τον φάκελο από όπου τρέχω το παρόν πρόγραμμα
setwd(current_file_dir(args))

# Διάβασμα του xlsx σε Data Frame
# TODO 3, 6, 7, 17, 19 could be turnt to factors
DATA1 = read.xlsx("Hotel_Data_Survey_2023.xlsx", sheetIndex=1, colClasses = c("numeric", "numeric", "character", "numeric", "numeric", "character", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric"))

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

# TODO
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

attach(readRDS("DATA2.rds"))

# θέμα 2a
print(calculate_cis_binom(DATA2, 'REGION_TWO'))

all_stats = calculate_all_basic_stats(DATA2)


