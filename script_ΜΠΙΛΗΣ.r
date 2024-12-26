# Version where following runs R version 4.2.0 (2022-04-22 ucrt)

# Εγκατάσταση του πακέτου xlsx και του rstudioapi
if (!requireNamespace("xlsx", quietly = TRUE)) {
  install.packages("xlsx", repos = "https://cran.rstudio.com/")
}

# Εισαγωγή Βιβλιοθηκών xlsx και rstudioapi
library(xlsx)

read_input <- function() {
	print(interactive())
	if( interactive() ) {
		print("1111")
		return(strsplit(readline("Enter file path of current r script: "), " "))
	} else {
		print("22222")
		return(commandArgs(trailingOnly = TRUE))
	}
}

# https://stackoverflow.com/questions/47044068/get-the-path-of-current-script
# Ορισμός του Path ώστε να παίρνουμε αυτό με βάσει το αρχείο που τρέχουμε
current_file_dir <- function() {
	
	# Παίρνω όλα τα arguments που έχω δώσει στην είσοδο όταν εκτέλεσα
	# Rscript.exe <param1> <param2> <param3> (συμπεριλαμβανομένου του script name)
	args <- read_input()

	# Βρίσκω το argument που έχω δώσει στην είσοδο το οποίο ξεκινά με --file
	file_arg <- grep("^--file=", args, value = TRUE)

	# Επιστρέφω το αποτέλεσμα
	if(length(file_arg) > 0) {
		if (dirname(file_arg) == ".") {
			return(getwd())
		} else {
			return(dirname(substr(file_arg, 8, nchar(file_arg))))
		}
	} else {
		stop("Δεν υπάρχει η παράμετρος ", file_arg, " στην είσοδο του Rscript.exe <param1> <param2> <param3>")
		exit()
	}
}

setwd(current_file_dir())
print(getwd())

# DATA1
DATA1 = read.xlsx("Hotel_Data_Survey_2023.xlsx", sheetIndex=1)