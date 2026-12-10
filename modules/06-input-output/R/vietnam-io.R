# Vietnam 2023 IO exercise. Use base R and the two supplied CSV files.
# Set the working directory to the folder that contains the data

accounts <- read.csv("data/vietnam-2023-accounts.csv")
accounts_online <- read.csv("https://jbayham.github.io/econ-463/modules/06-input-output/data/vietnam-2023-accounts.csv")
# Rows are input groups. Columns are buying industries. Purchases include imports.
z_import <- read.csv("https://jbayham.github.io/econ-463/modules/06-input-output/data/vietnam-2023-inputs.csv", row.names = "supplier")
Z <- as.matrix(z_import)
sectors <- accounts$sector
x <- setNames(accounts$output, sectors)  # trillion VND in the benchmark year
#Check if the rows and column names match
stopifnot(identical(rownames(Z), sectors), identical(colnames(Z), sectors), all(x > 0))

# Calculate the technical coefficients
A <- matrix(0,nrow = 7,ncol = 7,dimnames = list(colnames(Z),colnames(Z)))
for (buyer in colnames(Z)) {
  A[, buyer] <- Z[, buyer] / x[buyer]
}

# Start all seven final-demand changes at zero, then add the food order.
shock <- setNames(numeric(length(x)), sectors)
shock["food"] <- 1  # extra final food order, trillion VND at 2023 prices

# solve(M, b) finds the vector y that satisfies M times y = b.
I <- diag(x = 1, nrow = length(x), ncol = length(x))  # identity matrix, one row and column per industry

# Apply Vietnam's input recipes to every supplier round, including imported inputs.
open <- solve(I - A, shock)

# Check that gross requirements cover intermediate purchases plus the final order.
stopifnot(max(abs(open - A %*% open - shock)) < 1e-10)

# Apply the same wage shares to each round. Households spend part of their
# extra earnings on goods and services from all origins.
with_hh <- rbind(cbind(A, households = accounts$spending_per_income),
                 households = c(accounts$resident_labor_per_output,0))
new_I <- diag(x = 1, nrow = 8, ncol = 8)
closed <- solve(new_I - with_hh, c(shock, households = 0))
stopifnot(max(abs(closed - with_hh %*% closed - c(shock, 0))) < 1e-10)

# Compare sector requirements with household spending fixed and responding.
results <- data.frame(open, 
                      household_closed = closed[sectors],
                      induced = closed[sectors] - open)
print(round(A["ag", "food"], 4))  # VND of agricultural inputs per VND of food output
print(round(results, 4))
print(round(colSums(results), 4))  # sum the sector requirements, excluding household income
