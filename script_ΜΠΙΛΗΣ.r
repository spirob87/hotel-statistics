# Version where following runs R version 4.2.0 (2022-04-22 ucrt)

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
DATA1 = read.xlsx("Hotel_Data_Survey_2023.xlsx", sheetIndex=1)

print("Το αρχείο εισήχθηκε επιτυχώς")

# Περιγραφή των μεταβλητών κάθε αντικειμένου και των τύπων αυτών των μεταβλητών
# Καθώς και υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
str(DATA1)

# Υποτυπώδη δείγματα των δεδομένων (πώς ξεκινάνε κάθετα), ώστε να έχουμε
# μια ιδέα για τις τιμές τους
head(DATA1)


summary(DATA1)
