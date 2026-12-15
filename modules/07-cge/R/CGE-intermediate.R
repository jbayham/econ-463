# Module 7 | Intermediate inputs, slides 32–39 and 56–58
# Start here to load the base model from the course site.
# If you already ran CGE-base.R, keep that solution and your parameter choices.
if (!exists("after_show", inherits = FALSE)) {
  source("https://jbayham.github.io/econ-463/modules/07-cge/R/CGE-base.R", local = TRUE, echo = TRUE)
}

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
# At this fish price and labor split, calculate each firm's output, input, wage and rent.
firm_outcomes_at_price <- function(p, fish_labor) {
  list(fish = linked_firm(fish_labor, fish_capital, p, 1, b_fish),
       other = linked_firm(workers - fish_labor, other_capital, 1, p, b_other))
}

wage_gap <- function(p, fish_labor) {
  firms <- firm_outcomes_at_price(p, fish_labor)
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
  firms <- firm_outcomes_at_price(p, fish_labor)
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

# Fish supply minus purchases by Other and the household. A negative gap means a shortage.
fish_gap_with_inputs <- function(fish_labor, alpha = alpha_after) {
  s <- input_allocation(fish_labor, alpha)
  s[["fish_output"]] - s[["fish_input"]] - s[["fish_home"]]
}

# At 33 workers wage offers match, but is all the fish sold?
print(round(input_allocation(33)[c("fish_output", "fish_input", "fish_home")], 3))
print(round(fish_gap_with_inputs(33), 3))

# 1e. Find the labor allocation that clears fish. The inner price search
# above runs at EVERY labor guess. Both brackets cover all the exercises.
labor_range <- c(20, 50)
print(c(low = fish_gap_with_inputs(20), high = fish_gap_with_inputs(50)))
#first run on the alpha = .3 before the increased preference for fish
benchmark_labor <- uniroot(fish_gap_with_inputs, labor_range,
                           alpha = alpha_before, tol = 1e-11)$root
input_benchmark <- input_allocation(benchmark_labor, alpha_before)
print(round(input_benchmark, 4))
stopifnot(max(abs(input_benchmark[c("fish_labor", "fish_price", "income",
          "fish_output", "other_output", "fish_input", "other_input", "fish_home", "other_home")] -
          c(30, 1, 100, 40, 80, 10, 10, 30, 70))) < 1e-8)

# At unchanged prices the show still creates a shortage of five fish.
print(fish_gap_with_inputs(30, alpha = alpha_after))
input_labor <- uniroot(fish_gap_with_inputs, labor_range, tol = 1e-11)$root
with_inputs <- input_allocation(input_labor)

# Slide 39. Compare the same change in tastes under each technology.
# In CGE-base.R neither firm buys intermediate inputs. Add zero purchases for the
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
payment_sam <- function(s, wages = s[["wage"]]) {
  accounts <- rownames(benchmark_sam)
  m <- matrix(0, length(accounts), length(accounts), dimnames = list(accounts, accounts))
  p <- s[["fish_price"]]
  m["Fishing", "Other"] <- p * s[["fish_input"]]
  m["Other", "Fishing"] <- s[["other_input"]]
  # Both industries pay the same wage in this model.
  m["Labor", c("Fishing", "Other")] <- wages * s[c("fish_labor", "other_labor")]
  m["Capital", "Fishing"] <- s[["fish_rent"]] * fish_capital
  m["Capital", "Other"] <- s[["other_rent"]] * other_capital
  m["Household", c("Labor", "Capital")] <- rowSums(m[c("Labor", "Capital"), ])
  m["Fishing", "Household"] <- p * s[["fish_home"]]
  m["Other", "Household"] <- s[["other_home"]]
  m
}
stopifnot(max(abs(payment_sam(input_benchmark) - benchmark_sam)) < 1e-8)
inputs_sam <- payment_sam(with_inputs)
print(round(sam_totals(inputs_sam), 3), na.print = "")
