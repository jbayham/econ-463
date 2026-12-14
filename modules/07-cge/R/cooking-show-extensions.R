# Module 7 | Extend the cooking-show economy one step at a time.
# Run cooking-show.R first, or start here in the R, module or course directory.
# Keep 100 mobile workers, 30 boats, 70 other machines, and p_O = 1.
source("https://jbayham.github.io/econ-463/modules/07-cge/R/cooking-show.R")

# 1. Intermediate inputs: each industry buys from the other ----
# 1a. Rebuild the BEFORE-show benchmark at prices of one.
# Read across a row for receipts and down a column for payments.
# Fishing buys ice from Other. Other buys fish for prepared meals.
# Both goods cost one. The wage and each rental rate are 0.5.
benchmark_sam <- rbind(
  #             Fishing  Other  Labor  Capital  Household
  Fishing   = c(      0,    10,     0,       0,        30),
  Other     = c(     10,     0,     0,       0,        70),
  Labor     = c(     15,    35,     0,       0,         0),
  Capital   = c(     15,    35,     0,       0,         0),
  Household = c(      0,     0,    50,      50,         0)
)
colnames(benchmark_sam) <- rownames(benchmark_sam)
sam_totals <- function(payments) {
  receipts <- rowSums(payments)
  spending <- colSums(payments)
  stopifnot(identical(names(receipts), names(spending)),
            max(abs(receipts - spending)) < 1e-8)
  rbind(cbind(payments, Total = receipts),
        Total = c(spending, NA_real_))
}
print(sam_totals(benchmark_sam), na.print = "")
# These are benchmark cost shares. Input quantities can change with prices.
b_fish  <- benchmark_sam["Other", "Fishing"] / sum(benchmark_sam[, "Fishing"])  # 10/40
b_other <- benchmark_sam["Fishing", "Other"] / sum(benchmark_sam[, "Other"])    # 10/80

# 1b. Start with one firm. V is the old labor-capital CES composite.
# A second CES combines V with Z, purchases from the other industry.
# Both elasticities are 0.5. Reader p. 19 derives the two ratios below.
# Substitute Z/Q into 1/Q = (1 - b)^2 / V + b^2 / Z to get Q/V in linked_firm().

# Technical coefficients analog
input_ratio <- function(price, input_price, b) b * sqrt(price / input_price)
print(input_ratio(price = 1, input_price = c(1, 1.21), b = b_other))

#Given the workers and equipment available to this firm, and the prices it faces,
#how much should it produce,
#how many intermediate inputs should it purchase, and
#what can it afford to pay its workers and capital owners?
linked_firm <- function(labor, capital, price, input_price, b) {
  V <- output(labor, capital)
  z_per_q <- input_ratio(price, input_price, b)  # p * MP_Z = input price
  q_per_v <- (1 - b^2 / z_per_q) / (1 - b)^2    # substitute Z/Q into CES
  Q <- V * q_per_v
  Z <- Q * z_per_q
  # What is left for wages and rents after buying the intermediate input?
  v <- (price - input_price * z_per_q) * q_per_v  # value per unit of V

  c(gross = Q,
    input = Z,
    wage = v * mp_labor(labor, capital),
    rent = v * mp_capital(labor, capital))
}
print(linked_firm(30, 30, 1, 1, b_fish))  # 40 sold, 10 bought, wage = rent = 0.5

# 1c. At a trial labor allocation, find the fish price that equalizes wages.
# The same price is revenue for fishing and a cost for the other industry.
firms_at <- function(p, fish_labor) {
  list(fish = linked_firm(fish_labor, fish_capital, p, 1, b_fish),
       other = linked_firm(workers - fish_labor, other_capital, 1, p, b_other))
}

wage_gap <- function(p, fish_labor) {
  firms <- firms_at(p, fish_labor)
  firms$fish[["wage"]] - firms$other[["wage"]]
}
print(c(at_one = wage_gap(1, 33), at_two = wage_gap(2, 33)))

# Find the fish price at which both firms offer the same wage.
wage_equalizing_fish_price <- function(fish_labor) {
  uniroot(wage_gap, c(0.25, 4), fish_labor = fish_labor, tol = 1e-12)$root
}
print(wage_equalizing_fish_price(33))

# 1d. Follow the payments. Only wages and rentals go to the household.
# Names ending in _input say WHAT is bought. fish_input is fish used by the other firm.
input_allocation <- function(fish_labor, alpha = alpha_after) {
  p <- wage_equalizing_fish_price(fish_labor)  # Solve again at each labor guess.
  firms <- firms_at(p, fish_labor)
  fish_firm <- firms$fish
  other_firm <- firms$other
  wage <- fish_firm[["wage"]]
  income <- wage * workers + fish_firm[["rent"]] * fish_capital +
    other_firm[["rent"]] * other_capital
  basket <- purchases(alpha, income, p)
  c(fish_labor = fish_labor,
    other_labor = workers - fish_labor,
    wage = wage,
    fish_rent = fish_firm[["rent"]], other_rent = other_firm[["rent"]],
    fish_price = p,
    income = income,
    fish_output = fish_firm[["gross"]], other_output = other_firm[["gross"]],
    fish_input = other_firm[["input"]], other_input = fish_firm[["input"]],
    fish_home = basket[["fish"]], other_home = basket[["other"]])
}
input_gap <- function(fish_labor, alpha = alpha_after) {
  s <- input_allocation(fish_labor, alpha)
  s[["fish_output"]] - s[["fish_input"]] - s[["fish_home"]]
}

# At 33 workers wage offers match, but is all the fish sold?
print(round(input_allocation(33)[c("fish_output", "fish_input", "fish_home")], 3))
print(round(input_gap(33), 3))

# 1e. Find the labor allocation that clears fish. The inner price search
# above runs at EVERY labor guess. Both brackets cover all the exercises.
labor_range <- c(20, 50)
print(c(low = input_gap(20), high = input_gap(50)))
#first run on the alpha = .3 before the increased preference for fish
benchmark_labor <- uniroot(input_gap, labor_range, alpha = alpha_before, tol = 1e-11)$root
input_benchmark <- input_allocation(benchmark_labor, alpha_before)
print(round(input_benchmark, 4))
stopifnot(max(abs(input_benchmark[c("fish_labor", "fish_price", "income",
          "fish_output", "other_output", "fish_input", "other_input", "fish_home", "other_home")] -
          c(30, 1, 100, 40, 80, 10, 10, 30, 70))) < 1e-8)

# At unchanged prices the show still creates a shortage of five fish.
print(input_gap(30,alpha = alpha_after))
input_labor <- uniroot(input_gap, labor_range, tol = 1e-11)$root
with_inputs <- input_allocation(input_labor)

# Slide 39. Compare the same change in tastes under each technology.
# In cooking-show.R neither firm buys inputs. Add zero purchases for the
# table and match rows by name because the two scripts list prices differently.
no_input_column <- function(s) {
  s <- c(s, fish_input = 0, other_input = 0)
  s[names(input_benchmark)]
}
input_comparison <- cbind(no_inputs_before = no_input_column(before_show),
                          no_inputs_after = no_input_column(after_show),
                          inputs_before = input_benchmark,
                          inputs_after = with_inputs)
print(round(input_comparison, 4))

# 1f. Turn a solved allocation into payments at its own prices.
# The row names the recipient. The column names the payer.
payment_sam <- function(s) {
  accounts <- rownames(benchmark_sam)
  if ("school" %in% names(s) && s[["school"]] > 0) accounts <- c(accounts, "Government")
  if ("exports" %in% names(s) && s[["exports"]] > 0) accounts <- c(accounts, "Rest of world")
  m <- matrix(0, length(accounts), length(accounts), dimnames = list(accounts, accounts))
  p <- s[["fish_price"]]
  m["Fishing", "Other"] <- p * s[["fish_input"]]
  m["Other", "Fishing"] <- s[["other_input"]]
  m["Labor", c("Fishing", "Other")] <- s[["wage"]] * s[c("fish_labor", "other_labor")]
  m["Capital", "Fishing"] <- s[["fish_rent"]] * fish_capital
  m["Capital", "Other"] <- s[["other_rent"]] * other_capital
  m["Household", c("Labor", "Capital")] <- rowSums(m[c("Labor", "Capital"), ])
  m["Fishing", "Household"] <- p * s[["fish_home"]]
  m["Other", "Household"] <- s[["other_home"]]
  if ("Government" %in% accounts) {
    m["Government", "Household"] <- s[["tax"]]
    m["Fishing", "Government"] <- p * s[["school"]]
  }
  if ("Rest of world" %in% accounts) {
    # Assign imports to households and keep only domestic sales in the Other row.
    m["Other", "Household"] <- s[["other_home"]] - s[["imports"]]
    m["Fishing", "Rest of world"] <- p * s[["exports"]]
    m["Rest of world", "Household"] <- s[["imports"]]
  }
  m
}
stopifnot(max(abs(payment_sam(input_benchmark) - benchmark_sam)) < 1e-8)
inputs_sam <- payment_sam(with_inputs)
print(round(sam_totals(inputs_sam), 3), na.print = "")





###################################################################

# 2. Government: the school buys two fish before trade opens ----
# Begin at the new post-show equilibrium. A lump-sum household tax covers
# the full cost of those fish. Reprice the order at EVERY labor guess.
school_order <- 2
school_allocation <- function(fish_labor) {
  s <- input_allocation(fish_labor)
  s[["school"]] <- school_order
  s[["tax"]] <- s[["fish_price"]] * school_order
  disposable <- s[["income"]] - s[["tax"]]
  s[c("fish_home", "other_home")] <- purchases(alpha_after, disposable, s[["fish_price"]])
  s
}
school_gap <- function(fish_labor) {
  s <- school_allocation(fish_labor)
  s[["fish_output"]] - s[["fish_input"]] - s[["fish_home"]] - s[["school"]]
}

# Freeze the price first. The tax releases 0.35 * 2 = 0.70 private fish.
at_input_prices <- school_allocation(input_labor)
print(round(at_input_prices[c("fish_price", "tax", "fish_home")], 4))
print(school_gap(input_labor))  # -1.30 fish, since the school wants two

# Now let the wage, price and intermediate purchases adjust together.
school_labor <- uniroot(school_gap, labor_range, tol = 1e-11)$root
with_school <- school_allocation(school_labor)
print(round(with_school, 4))
school_sam <- payment_sam(with_school)
print(round(sam_totals(school_sam), 3), na.print = "")

# 3. Trade: keep the school and add a foreign order for four fish ----
# All receipts buy imports of the other good at price one. There is no
# borrowing. Imported and domestic other goods are perfect substitutes.
fish_exports <- 4
trade_allocation <- function(fish_labor) {
  s <- school_allocation(fish_labor)
  s[["exports"]] <- fish_exports
  s[["imports"]] <- s[["fish_price"]] * fish_exports
  s
}
trade_gap <- function(fish_labor) {
  school_gap(fish_labor) - fish_exports
}
print(trade_gap(school_labor))  # -4 fish, before any further adjustment
trade_labor <- uniroot(trade_gap, labor_range, tol = 1e-11)$root
with_trade <- trade_allocation(trade_labor)
trade_sam <- payment_sam(with_trade)
print(round(sam_totals(trade_sam), 3), na.print = "")

# Only the comparison table and checks need zeros for flows introduced later.
for_comparison <- function(s) {
  flows <- c("school", "tax", "exports", "imports")
  s[setdiff(flows, names(s))] <- 0
  s
}

# Read across each row. Where did the fish for each new buyer come from?
extension_stages <- cbind(no_inputs = for_comparison(no_input_column(after_show)),
                          with_inputs = for_comparison(with_inputs),
                          with_school = for_comparison(with_school),
                          with_trade)
print(round(extension_stages, 4))
fish_sources <- function(old, new) {
  c(extra_output = new[["fish_output"]] - old[["fish_output"]],
    released_by_firm = old[["fish_input"]] - new[["fish_input"]],
    released_by_household = old[["fish_home"]] - new[["fish_home"]])
}
print(round(cbind(school = fish_sources(with_inputs, with_school),
                  exports = fish_sources(with_school, with_trade)), 4))

# Audit each equilibrium. Check BOTH markets even though only fish was solved.
account_gaps <- function(s) {
  s <- for_comparison(s)
  p <- s[["fish_price"]]
  c(fish = s[["fish_output"]] - s[["fish_input"]] - s[["fish_home"]] -
           s[["school"]] - s[["exports"]],
    other = s[["other_output"]] + s[["imports"]] - s[["other_input"]] - s[["other_home"]],
    household = s[["income"]] - s[["tax"]] - p * s[["fish_home"]] - s[["other_home"]],
    school = s[["tax"]] - p * s[["school"]],
    trade = p * s[["exports"]] - s[["imports"]],
    fishing = p * s[["fish_output"]] - s[["other_input"]] -
              s[["wage"]] * s[["fish_labor"]] - s[["fish_rent"]] * fish_capital,
    other_firm = s[["other_output"]] - p * s[["fish_input"]] -
                 s[["wage"]] * s[["other_labor"]] - s[["other_rent"]] * other_capital)
}
checks <- cbind(input_benchmark = account_gaps(input_benchmark),
                apply(extension_stages, 2, account_gaps))
print(round(checks, 9))
stopifnot(max(abs(checks)) < 1e-8)

# Optional graphs in RStudio. Source lecture-figures.R from this same folder,
# then run draw_input_demand(), draw_wage_bids() or draw_extension_roots().
