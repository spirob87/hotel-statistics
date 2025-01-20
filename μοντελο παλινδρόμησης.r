	print("Θέμα 3α")
	# Θέμα 3α
	# Keep only columns with more than one unique level
	DATA2_filtered = DATA2[, sapply(DATA2, function(x) length(unique(na.omit(x))) > 1)]

	# Αρχικό πλήρες μοντέλο (χρήση όλων των μεταβλητών)
	full_model = lm(TURNOVER2023 ~ ., data = DATA2_filtered)

	# Αρχικό ελάχιστο μοντέλο (χρήση μόνο του σταθερού όρου β0)
	null_model = lm(TURNOVER2023 ~ 1, data = DATA2_filtered)

	# Forward Stepwise Selection
	forward_model = step(null_model, 
                      	scope = list(lower = null_model, upper = full_model), 
                      	direction = "forward", 
                      	trace = TRUE) # Ενεργοποίηση εκτύπωσης βημάτων

	# Backward Stepwise Selection
	backward_model = step(full_model, 
                       direction = "backward", 
                       trace = TRUE) # Ενεργοποίηση εκτύπωσης βημάτων

	# Προβολή των αποτελεσμάτων του μοντέλου
	summary(backward_model)

	# Τελική αξιολόγηση του backward model (ως παράδειγμα)
	dev.new()
	par(mfrow = c(2, 2)) # Διαγνωστικά διαγράμματα
	plot(backward_model)