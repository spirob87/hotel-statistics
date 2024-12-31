# Version where following runs R version 4.2.0 (2022-04-22 ucrt)

# Clear all memory workspace
rm(list = ls())

# Εγκατάσταση του πακέτου xlsx και του rstudioapi
if (!requireNamespace("xlsx", quietly = TRUE)) {
  install.packages("xlsx", repos = "https://cran.rstudio.com/")
}

# Εισαγωγή Βιβλιοθηκών xlsx και rstudioapi
library(xlsx)

read_input <- function() {
	if( interactive() ) {
		# TODO
		return("C:\\Users\\Bilis\\Desktop\\metaptixiako-oikonomika\\script_ΜΠΙΛΗΣ.r")
	} else {
		return(commandArgs(trailingOnly = FALSE))
	}
}

# https://stackoverflow.com/questions/47044068/get-the-path-of-current-script
# Ορισμός του Path ώστε να παίρνουμε αυτό με βάσει το αρχείο που τρέχουμε
current_file_dir <- function(args) {

	# Βρίσκω το argument που έχω δώσει στην είσοδο το οποίο ξεκινά με --file
	if (interactive()) {
		file_arg <- args
	} else {
		file_arg <- grep("^--file=", args, value = TRUE)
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

# Παίρνω όλα τα arguments που έχω δώσει στην είσοδο όταν εκτέλεσα
# Rscript.exe <param1> <param2> <param3> (συμπεριλαμβανομένου του script name)
args <- read_input()

# Αρχικοποιώ τον φάκελο από όπου τρέχω το παρόν πρόγραμμα
setwd(current_file_dir(args))

# Διάβασμα του xlsx σε Data Frame
# TODO 3, 6, 7, 17, 19 could be turnt to factors
DATA1 = read.xlsx("Hotel_Data_Survey_2023.xlsx", sheetIndex=1, colClasses = c("numeric", "numeric", "character", "numeric", "numeric", "character", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "character", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric"))

print("Το αρχείο εισήχθηκε επιτυχώς")

DATA1$REGION <- as.factor(DATA1$REGION)
DATA1$OPERATION <- as.factor(DATA1$OPERATION)
DATA1$CHAIN <- as.factor(DATA1$CHAIN)
DATA1$HOTELEMPLOYEES01 <- as.factor(DATA1$HOTELEMPLOYEES01)
DATA1$BOOKINGOTA <- as.factor(DATA1$BOOKINGOTA)

# Περιγραφή των μεταβλητών κάθε αντικειμένου και των τύπων αυτών των μεταβλητών
# Καθώς και υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
str(DATA1)

# Υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
head(DATA1)

# TODO
summary(DATA1)

# Αύξων Αριθμός
sort(unique(DATA1$aa))
summary(DATA1$aa)

# Αστέρια
sort(unique(DATA1$STARS))
summary(DATA1$STARS)

# Περιφέρεια
unique(DATA1$REGION)
summary(DATA1$REGION)
summary(DATA1$REGION)

# Αριθμός δωματίων ξενοδοχείου
sort(unique(DATA1$ROOMS))
summary(unique(DATA1$ROOMS))

# Αριθμός κλινών ξενοδοχείου
sort(unique(DATA1$BEDS))
summary(unique(DATA1$BEDS))

# Λειτουργία ξενοδοχείου (Εποχική ή Συνεχής)
unique(DATA1$OPERATION)
summary(DATA1$OPERATION)

# Ξενοδοχεία που δήλωσαν ότι ανήκουν ή δεν ανήκουν σε ξενοδοχειακή αλυσίδα (YES=ανήκουν, ΝΟ=δεν ανήκουν)
unique(DATA1$CHAIN)
summary(DATA1$CHAIN)

# Μήνες λειτουργίας ξενοδοχείου
unique(DATA1$MONTHS)
summary(DATA1$MONTHS)

# Μέση τιμή διάθεσης δίκλινου δωματίου Μάιος 2023
unique(DATA1$ARR0523)
summary(DATA1$ARR0523)

# Μέση τιμή διάθεσης δίκλινου δωματίου Αύγουστος 2023
unique(DATA1$ARR0823)
summary(DATA1$ARR0823)

# Μέση τιμή διάθεσης δίκλινου δωματίου Οκτώβριος 2023
unique(DATA1$ARR1023)
summary(DATA1$ARR1023)

# Μέση μηνιαία πληρότητα Μάιος 2023
unique(DATA1$OR0523)
summary(DATA1$OR0523)

# Μέση μηνιαία πληρότητα Αύγουστος 2023
unique(DATA1$OR0823)
summary(DATA1$OR0823)

# Μέση μηνιαία πληρότητα Οκτώβριος 2023
unique(DATA1$OR1023)
summary(DATA1$OR1023)

# Ετήσιος τζίρος ξενοδοχείου 2023
unique(DATA1$TURNOVER2023)
summary(DATA1$TURNOVER2023)

# Ποσοστό αλλοδαπών τουριστών 2023
unique(DATA1$FOREIGNSPCNT)
summary(DATA1$FOREIGNSPCNT)

# Ξενοδοχεία που δήλωσαν ότι έχουν κρατήσεις μέσω Online Tour Agents (ΟΤΑ) (Booking κλπ)
unique(DATA1$BOOKINGOTA)
summary(DATA1$BOOKINGOTA)

# Ποσοστό κρατήσεων μέσω ΟΤΑ
unique(DATA1$BOOKINGOTAPCNT)
summary(DATA1$BOOKINGOTAPCNT)

# Ξενοδοχεία που απασχολούν εργαζόμενους με εξαρτημένη σχέση εργασίας (1 απασχολούν, 2 δεν απασχολούν μισθωτούς)
unique(DATA1$HOTELEMPLOYEES01)
summary(DATA1$HOTELEMPLOYEES01)

# Αριθμός μισθωτών εργαζομένων στα ξενοδοχεία, Μάιος 2023
unique(DATA1$EMPLOYEES0523)
summary(DATA1$EMPLOYEES0523)

# Αριθμός μισθωτών εργαζομένων στα ξενοδοχεία, Αύγουστος 2023
unique(DATA1$EMPLOYEES0823)
summary(DATA1$EMPLOYEES0823)

# Ετήσιο άμεσο μισθολογικό κόστος 2023
unique(DATA1$DIRECTEMPLCOST23)
summary(DATA1$DIRECTEMPLCOST23)

# Ετήσιο έμμεσο μισθολογικό κόστος 2023
unique(DATA1$INDIRECTEMPLCOST23)
summary(DATA1$INDIRECTEMPLCOST23)






# Θέμα 1β
DATA1$REGION_TWO <- as.factor(ifelse(DATA1$REGION %in% c("ATTIKI", "CENTRAL MACEDONIA", "PELOPONNESE", "EAST MACEDONIA THRACE", "THESSALY", "WEST GREECE", "IPEIROS", "CENTRAL GREECE", "WEST MACEDONIA"), "Mainland", "Island"))
str(DATA1)
unique(DATA1$REGION_TWO)
summary(DATA1$REGION_TWO)






# θέμα 1c
median_turnover_stars1 <- median(DATA1$TURNOVER2023[DATA1$STARS == 1], na.rm = TRUE)
median_turnover_stars2 <- median(DATA1$TURNOVER2023[DATA1$STARS == 2], na.rm = TRUE)
median_turnover_stars3 <- median(DATA1$TURNOVER2023[DATA1$STARS == 3], na.rm = TRUE)
median_turnover_stars4 <- median(DATA1$TURNOVER2023[DATA1$STARS == 4], na.rm = TRUE)
median_turnover_stars5 <- median(DATA1$TURNOVER2023[DATA1$STARS == 5], na.rm = TRUE)
DATA1$TURNOVER2023 <- ifelse(DATA1$TURNOVER2023 < 1000 & !is.na(DATA1$TURNOVER2023), DATA1$TURNOVER2023 * 1000, DATA1$TURNOVER2023)
unique(DATA1$TURNOVER2023)
summary(DATA1$TURNOVER2023)
DATA1$TURNOVER2023 <- ifelse(is.na(DATA1$TURNOVER2023) & DATA1$STARS==1, median_turnover_stars1, DATA1$TURNOVER2023)
unique(DATA1$TURNOVER2023)
summary(DATA1$TURNOVER2023)
DATA1$TURNOVER2023 <- ifelse(is.na(DATA1$TURNOVER2023) & DATA1$STARS==2, median_turnover_stars2, DATA1$TURNOVER2023)
unique(DATA1$TURNOVER2023)
summary(DATA1$TURNOVER2023)
DATA1$TURNOVER2023 <- ifelse(is.na(DATA1$TURNOVER2023) & DATA1$STARS==3, median_turnover_stars3, DATA1$TURNOVER2023)
unique(DATA1$TURNOVER2023)
summary(DATA1$TURNOVER2023)
DATA1$TURNOVER2023 <- ifelse(is.na(DATA1$TURNOVER2023) & DATA1$STARS==4, median_turnover_stars4, DATA1$TURNOVER2023)
unique(DATA1$TURNOVER2023)
summary(DATA1$TURNOVER2023)
DATA1$TURNOVER2023 <- ifelse(is.na(DATA1$TURNOVER2023) & DATA1$STARS==5, median_turnover_stars5, DATA1$TURNOVER2023)
unique(DATA1$TURNOVER2023)
summary(DATA1$TURNOVER2023)

