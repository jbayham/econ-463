# Vietnam 2023 IO exercise. Use base R and the two supplied CSV files.
# Set the working directory to the Module 6 folder (containing data/), or
# run Rscript modules/06-input-output/R/vietnam-io.R from the course root.
data_dir <- if (dir.exists("modules/06-input-output/data")) {
  "modules/06-input-output/data"
} else {
  "data"
}
accounts <- read.csv(file.path(data_dir, "vietnam-2023-accounts.csv"))
inputs <- read.csv(file.path(data_dir, "vietnam-2023-inputs.csv"))
sectors <- accounts$sector
x <- setNames(accounts$output, sectors)  # trillion VND in the benchmark year

flows <- function(basis) {
  block <- inputs[inputs$basis == basis, ]
  stopifnot(identical(block$supplier, sectors), all(sectors %in% names(block)))
  z <- as.matrix(block[, sectors])
  rownames(z) <- block$supplier
  z
}
stopifnot(all(x > 0))
# Excel uses purchases from domestic and foreign suppliers at purchasers’ prices.
Z_excel <- flows("all_origins")
A_excel <- Z_excel
for (buyer in colnames(Z_excel)) {
  A_excel[, buyer] <- Z_excel[, buyer] / x[buyer]
}

# For the domestic output model, build A from estimated Vietnamese producer sales.
Z <- flows("domestic_producer")
A <- Z
for (buyer in colnames(Z)) {
  A[, buyer] <- Z[, buyer] / x[buyer]
}

I <- diag(length(x))
shock <- setNames(numeric(length(x)), sectors)
shock["food"] <- 1  # extra final sales of domestic food, trillion VND
open <- solve(I - A, shock)
stopifnot(max(abs(open - A %*% open - shock)) < 1e-10)

# One pooled household account receives resident labor earnings and buys
# domestic output. Other income and the outside buyer's order are exogenous.
with_hh <- rbind(cbind(A, households = accounts$domestic_spending_per_income),
                 households = c(accounts$resident_labor_per_output, 0))
closed <- solve(diag(nrow(with_hh)) - with_hh, c(shock, households = 0))
stopifnot(max(abs(closed - with_hh %*% closed - c(shock, 0))) < 1e-10)

# In the additional production, replace one fifth of food processors'
# domestic agricultural purchases with imports. Keep all other entries fixed.
lower_sourcing <- A
lower_sourcing["ag", "food"] <- 0.8 * A["ag", "food"]
sensitivity <- solve(I - lower_sourcing, shock)
results <- data.frame(open, household_closed = closed[sectors],
                      induced = closed[sectors] - open, lower_sourcing = sensitivity)
print(round(c(all_origins = A_excel["ag", "food"], domestic = A["ag", "food"]), 4))
print(round(results, 4))
print(round(colSums(results), 4))  # industry output only
