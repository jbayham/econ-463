# River and Harbor: rebuild the Excel migration calculation in base R.
# Open in RStudio. Select a line or block and click Run.
# In base R, paste the same block into the Console. Run from the top.

# 1. Use R as a calculator. What population ratio did the board give?
(10 - 2.5) / 100
exp((10 - 2.5) / 100)

# 2. These inputs match C6:C10 in the excel file. Type log_productivity to inspect C9's value.
s <- 0.25         # Household land budget share
t <- 0.20         # Firm land cost share
log_amenity <- 0        # C8: ln(A_R / A_H)
log_productivity <- 0.04 # C9: ln(B_R / B_H)
total_workers <- 1000
q_start <- 1      # B16: 500 workers in each region

# 3. Turn one Excel row into a function. Run the entire definition together.
one_trial <- function(q, trial) {
  river <- total_workers * q / (1 + q)          # C: River workers
  harbor <- total_workers - river               # D: Harbor workers
  wage <- 100 * exp(log_productivity) * q^(-t)           # E: wage index, Harbor = 100
  # F: Define rent using the exponent 1 - t.
  # G: Define utility from the amenity ratio and the wage and rent ratios.
  # H: Define next_q using q and the utility ratio.
  # Define gap as 100 times the natural log of the utility ratio (log() in R).
  # Add rent, utility, next_q and gap to the table below as you define them.
  data.frame(trial, q, river, harbor, wage)
}
first <- one_trial(q_start, 0)
print(first)

one_trial(q=1,trial = 2)

# 4. Once the other columns are in the table, use first$next_q in trial 1.
# Compare both rows with the worksheet before writing the loop.

# 5. Build the loop in class. Start again at q_start and save each row.
# At each trial: compute the row, append it, check abs(gap) < 0.001,
# then pass next_q to the next trial. The worksheet allows trials 0 to 30.
# Convert the last rent and wage indexes to graph coordinates with 100*log(index/100).
# How many more workers live in River than the original 500?

# If time permits, reset to parks only: log_amenity <- 0.02 and log_productivity <- 0. Repeat from trial 0.
