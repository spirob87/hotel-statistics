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
DATA1 = read.xlsx("Hotel_Data_Survey_2023.xlsx", sheetIndex=1, colClasses = c("numeric", "numeric", "character", "numeric", "numeric", "factor", "factor", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "numeric", "factor", "numeric", "factor", "numeric", "numeric", "numeric", "numeric"))

print("Το αρχείο εισήχθηκε επιτυχώς")

# Περιγραφή των μεταβλητών κάθε αντικειμένου και των τύπων αυτών των μεταβλητών
# Καθώς και υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
str(DATA1)

# Υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
head(DATA1)

# 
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
summary(as.numeric(DATA1$MONTHS))
summary(DATA1$MONTHS)

# Μέση τιμή διάθεσης δίκλινου δωματίου Μάιος 2023
unique(DATA1$ARR0523)
sort(as.numeric(unique(DATA1$ARR0523)))
summary(as.numeric(DATA1$ARR0523))
summary(DATA1$ARR0523)

# Μέση τιμή διάθεσης δίκλινου δωματίου Αύγουστος 2023
unique(DATA1$ARR0823)
sort(as.numeric(unique(DATA1$ARR0823)))
summary(as.numeric(DATA1$ARR0823))
summary(DATA1$ARR0823)

# Μέση τιμή διάθεσης δίκλινου δωματίου Οκτώβριος 2023
unique(DATA1$ARR1023)
sort(as.numeric(unique(DATA1$ARR1023)))
summary(as.numeric(DATA1$ARR1023))
summary(DATA1$ARR1023)

# Μέση μηνιαία πληρότητα Μάιος 2023
unique(DATA1$OR0523)
sort(as.numeric(unique(DATA1$OR0523)))
summary(as.numeric(DATA1$OR0523))
summary(DATA1$OR0523)

# Μέση μηνιαία πληρότητα Αύγουστος 2023
unique(DATA1$OR0823)
sort(as.numeric(unique(DATA1$OR0823)))
summary(as.numeric(DATA1$OR0823))
summary(DATA1$OR0823)

# Μέση μηνιαία πληρότητα Οκτώβριος 2023
unique(DATA1$OR1023)
sort(as.numeric(unique(DATA1$OR1023)))
summary(as.numeric(DATA1$OR1023))
summary(DATA1$OR1023)

# Ετήσιος τζίρος ξενοδοχείου 2023
unique(DATA1$TURNOVER2023)
sort(as.numeric(unique(DATA1$TURNOVER2023)))
summary(as.numeric(DATA1$TURNOVER2023))
summary(DATA1$TURNOVER2023)

# Ποσοστό αλλοδαπών τουριστών 2023
unique(DATA1$FOREIGNSPCNT)
sort(as.numeric(unique(DATA1$FOREIGNSPCNT)))
summary(as.numeric(DATA1$FOREIGNSPCNT))
summary(DATA1$FOREIGNSPCNT)

# Ξενοδοχεία που δήλωσαν ότι έχουν κρατήσεις μέσω Online Tour Agents (ΟΤΑ) (Booking κλπ)
unique(DATA1$BOOKINGOTA)
summary(DATA1$BOOKINGOTA)

# Ποσοστό κρατήσεων μέσω ΟΤΑ
unique(DATA1$BOOKINGOTAPCNT)
sort(as.numeric(unique(DATA1$BOOKINGOTAPCNT)))
summary(as.numeric(DATA1$BOOKINGOTAPCNT))
summary(DATA1$BOOKINGOTAPCNT)

# Ξενοδοχεία που απασχολούν εργαζόμενους με εξαρτημένη σχέση εργασίας (1 απασχολούν, 2 δεν απασχολούν μισθωτούς)
unique(DATA1$HOTELEMPLOYEES01)
summary(DATA1$HOTELEMPLOYEES01)

# Αριθμός μισθωτών εργαζομένων στα ξενοδοχεία, Μάιος 2023
unique(DATA1$EMPLOYEES0523)
sort(as.numeric(unique(DATA1$EMPLOYEES0523)))
summary(as.numeric(DATA1$EMPLOYEES0523))
summary(DATA1$EMPLOYEES0523)

# Αριθμός μισθωτών εργαζομένων στα ξενοδοχεία, Αύγουστος 2023
unique(DATA1$EMPLOYEES0823)
sort(as.numeric(unique(DATA1$EMPLOYEES0823)))
summary(as.numeric(DATA1$EMPLOYEES0823))
summary(DATA1$EMPLOYEES0823)

# Ετήσιο άμεσο μισθολογικό κόστος 2023
unique(DATA1$DIRECTEMPLCOST23)
sort(as.numeric(unique(DATA1$DIRECTEMPLCOST23)))
summary(as.numeric(DATA1$DIRECTEMPLCOST23))
summary(DATA1$DIRECTEMPLCOST23)

# Ετήσιο έμμεσο μισθολογικό κόστος 2023
unique(DATA1$INDIRECTEMPLCOST23)
sort(as.numeric(unique(DATA1$INDIRECTEMPLCOST23)))
summary(as.numeric(DATA1$INDIRECTEMPLCOST23))
summary(DATA1$INDIRECTEMPLCOST23)

# > as.numeric("")
# [1] NA
# > as.numeric(unique(""))
# [1] NA
# > sort(as.numeric(unique("")))
# numeric(0)
# > sort(as.numeric(unique(c("", 0))))
# [1] 0
