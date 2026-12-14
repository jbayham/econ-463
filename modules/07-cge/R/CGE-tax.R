# Module 7 | Two fish taxes, slides 40–54
# CGE-intermediate.R loads CGE-base.R and solves the economy with purchased inputs.
# Keep that solution if you have already run it in this session.
if (!exists("inputs_sam", inherits = FALSE)) {
  source("https://jbayham.github.io/econ-463/modules/07-cge/R/CGE-intermediate.R", local = TRUE, echo = TRUE)
}

# 2. Government buys two units of Other in both cases (p_O = 1) ----
# Compare each experiment with the same post-show economy from CGE-intermediate.R.
# The tax rate adjusts so the government can pay its bill without borrowing.
gov_other <- 2

# 2a. Case A: tax only wages earned in fishing ----
# At the old prices, hold the two firms' gross payments fixed for a moment.
# Which part of household income is taxed? How does the private basket change?
old_payroll <- with_inputs[["wage"]] * input_labor
trial_rate <- gov_other / old_payroll
trial_budget <- with_inputs[["income"]] - trial_rate * old_payroll
trial_basket <- purchases(alpha_after, trial_budget, with_inputs[["fish_price"]])
print(round(c(fishing_payroll = old_payroll, rate = trial_rate,
              disposable = trial_budget, trial_basket), 5))

# Workers compare take-home wages. The tax per fishing worker is
# tau * w_F = G / L_F because tau * w_F * L_F = G.
net_wage_gap <- function(p, fish_labor) {
  firms <- firms_at(p, fish_labor)
  fish_take_home <- firms$fish[["wage"]] - gov_other / fish_labor
  fish_take_home - firms$other[["wage"]]
}
# At the old price, which industry offers the higher take-home wage?
print(net_wage_gap(with_inputs[["fish_price"]], input_labor))

fish_wage_allocation <- function(fish_labor) {
  # Inner search: what producer price makes net wage offers equal?
  p <- uniroot(net_wage_gap, c(0.25, 4), fish_labor = fish_labor, tol = 1e-12)$root
  firms <- firms_at(p, fish_labor)
  fish_wage <- firms$fish[["wage"]]
  other_wage <- firms$other[["wage"]]
  other_labor <- workers - fish_labor

  # Gross wage offers now differ. Add the two payrolls separately.
  fish_payroll <- fish_wage * fish_labor
  fish_wage_rate <- gov_other / fish_payroll
  tax <- fish_wage_rate * fish_payroll
  rents <- firms$fish[["rent"]] * fish_capital + firms$other[["rent"]] * other_capital
  income <- fish_payroll + other_wage * other_labor + rents
  disposable <- income - tax
  basket <- purchases(alpha_after, disposable, p)

  c(fish_labor = fish_labor, other_labor = other_labor,
    fish_wage = fish_wage, other_wage = other_wage,
    fish_rent = firms$fish[["rent"]], other_rent = firms$other[["rent"]],
    fish_price = p, fish_wage_rate = fish_wage_rate,
    income = income, gov_other = gov_other, tax = tax, disposable = disposable,
    fish_output = firms$fish[["gross"]], other_output = firms$other[["gross"]],
    fish_input = firms$other[["input"]], other_input = firms$fish[["input"]],
    fish_home = basket[["fish"]], other_home = basket[["other"]])
}

# 2b. Outer search: find the allocation where all fish are sold. ----
payroll_gap <- function(fish_labor) {
  s <- fish_wage_allocation(fish_labor)
  s[["fish_output"]] - s[["fish_input"]] - s[["fish_home"]]
}
fish_wage_root <- uniroot(payroll_gap, labor_range, tol = 1e-11)$root
with_fish_wage_tax <- fish_wage_allocation(fish_wage_root)
print(round(with_fish_wage_tax, 5))
net_fish_wage <- (1 - with_fish_wage_tax[["fish_wage_rate"]]) * with_fish_wage_tax[["fish_wage"]]
print(c(take_home_fishing = net_fish_wage, take_home_other = with_fish_wage_tax[["other_wage"]]))
stopifnot(abs(net_fish_wage - with_fish_wage_tax[["other_wage"]]) < 1e-8)
# Add a government row for taxes collected and a column for purchases.
# Case A uses two gross wages. In case B the firms pay a common wage.
tax_sam <- function(s) {
  wage_tax <- "fish_wage_rate" %in% names(s)
  wages <- if (wage_tax) s[c("fish_wage", "other_wage")] else s[["wage"]]
  m <- payment_sam(s, wages)
  m <- rbind(cbind(m, Government = 0), Government = 0)
  m["Other", "Government"] <- s[["gov_other"]]  # p_O = 1
  if (wage_tax) {
    # Withhold the tax before labor income reaches the household.
    m["Government", "Labor"] <- s[["fish_wage_rate"]] * m["Labor", "Fishing"]
    m["Household", "Labor"] <- m["Household", "Labor"] - m["Government", "Labor"]
  } else {
    # The household pays the tax when it buys fish.
    m["Government", "Household"] <- s[["consumption_rate"]] * m["Fishing", "Household"]
  }
  m
}
fish_wage_sam <- tax_sam(with_fish_wage_tax)
print(round(sam_totals(fish_wage_sam), 3), na.print = "")

# 2c. Case B: tax only the fish that households buy ----
# Remove all factor taxes. The other firm still buys fish at the producer price.
# alpha * Y is spending on fish INCLUDING tax. The fleet receives alpha * Y - G
# from households. Divide G by that pretax amount to get the tax rate.
consumption_allocation <- function(fish_labor) {
  s <- input_allocation(fish_labor)  # Gross wages again match across industries.
  fish_budget <- alpha_after * s[["income"]]
  stopifnot(fish_budget > gov_other)
  consumption_rate <- gov_other / (fish_budget - gov_other)
  consumer_price <- (1 + consumption_rate) * s[["fish_price"]]

  # The tax is in the price. Subtracting it from income too would count it twice.
  basket <- purchases(alpha_after, s[["income"]], consumer_price)
  s[c("fish_home", "other_home")] <- basket
  tax <- (consumer_price - s[["fish_price"]]) * s[["fish_home"]]
  c(s, gov_other = gov_other, consumption_rate = consumption_rate,
    consumer_price = consumer_price, tax = tax, disposable = s[["income"]])
}
consumption_gap <- function(fish_labor) {
  s <- consumption_allocation(fish_labor)
  s[["fish_output"]] - s[["fish_input"]] - s[["fish_home"]]
}
print(consumption_gap(input_labor))  # How much fish is left at the old allocation?
consumption_root <- uniroot(consumption_gap, labor_range, tol = 1e-11)$root
with_consumption_tax <- consumption_allocation(consumption_root)
print(round(with_consumption_tax, 5))
consumption_sam <- tax_sam(with_consumption_tax)
print(round(sam_totals(consumption_sam), 3), na.print = "")

# 2d. Compare the two ways to raise the same revenue ----
# Use the budget available at the prices the household actually faces.
# A lowers income. B puts the tax in the fish price.
tax_outcomes <- rbind(
  rate_percent = 100 * c(with_fish_wage_tax[["fish_wage_rate"]], with_consumption_tax[["consumption_rate"]]),
  fish_labor = c(fish_wage_root, consumption_root),
  producer_price = c(with_fish_wage_tax[["fish_price"]], with_consumption_tax[["fish_price"]]),
  consumer_price = c(with_fish_wage_tax[["fish_price"]], with_consumption_tax[["consumer_price"]]),
  private_budget = c(with_fish_wage_tax[["disposable"]], with_consumption_tax[["disposable"]]),
  fish_home = c(with_fish_wage_tax[["fish_home"]], with_consumption_tax[["fish_home"]]),
  other_home = c(with_fish_wage_tax[["other_home"]], with_consumption_tax[["other_home"]]),
  revenue = c(with_fish_wage_tax[["tax"]], with_consumption_tax[["tax"]]))
colnames(tax_outcomes) <- c("fishing_wages", "household_fish")
print(round(tax_outcomes, 5))

# 2e. How much would switching from A to B be worth at A's prices? ----
# With p_O = 1, the cost-of-living index uses the household's fish price.
price_index <- tax_outcomes["consumer_price", ]^alpha_after
budget_A <- tax_outcomes["private_budget", "fishing_wages"]
budget_B <- tax_outcomes["private_budget", "household_fish"]
equivalent_income <- budget_B * price_index[["fishing_wages"]] / price_index[["household_fish"]]
ev <- equivalent_income - budget_A
print(round(c(budget_A = budget_A, cost_of_B_at_A_prices = equivalent_income, EV = ev), 6))

# Check the same EV directly from utility. The taste share and G are identical.
utility <- tax_outcomes["fish_home", ]^alpha_after * tax_outcomes["other_home", ]^(1 - alpha_after)
ev_from_baskets <- budget_A * (utility[["household_fish"]] / utility[["fishing_wages"]] - 1)
stopifnot(abs(ev - ev_from_baskets) < 1e-8)

# Audit each market, both household budgets and the government account.
# The SAM checks above also verify payments by industry and factor.
account_gaps <- function(s) {
  p <- s[["fish_price"]]
  if ("fish_wage_rate" %in% names(s)) {
    wages <- s[["fish_wage"]] * s[["fish_labor"]] + s[["other_wage"]] * s[["other_labor"]]
    direct_tax <- s[["fish_wage_rate"]] * s[["fish_wage"]] * s[["fish_labor"]]
    buyer_price <- p
  } else {
    wages <- s[["wage"]] * workers
    direct_tax <- 0
    buyer_price <- if ("consumer_price" %in% names(s)) s[["consumer_price"]] else p
  }
  rents <- fish_capital * s[["fish_rent"]] + other_capital * s[["other_rent"]]
  sales_tax <- (buyer_price - p) * s[["fish_home"]]
  if (!("gov_other" %in% names(s))) s <- c(s, gov_other = 0, tax = 0, disposable = s[["income"]])
  c(fish = s[["fish_output"]] - s[["fish_input"]] - s[["fish_home"]],
    other = s[["other_output"]] - s[["other_input"]] - s[["other_home"]] - s[["gov_other"]],
    labor = workers - s[["fish_labor"]] - s[["other_labor"]],
    gross_income = wages + rents - s[["income"]],
    disposable = s[["income"]] - direct_tax - s[["disposable"]],
    spending = s[["disposable"]] - buyer_price * s[["fish_home"]] - s[["other_home"]],
    revenue = direct_tax + sales_tax - s[["tax"]],
    government = s[["tax"]] - s[["gov_other"]])
}
checks <- cbind(inputs_before = account_gaps(input_benchmark),
                inputs_after = account_gaps(with_inputs),
                fishing_wages = account_gaps(with_fish_wage_tax),
                household_fish = account_gaps(with_consumption_tax))
print(round(checks, 9))
stopifnot(max(abs(checks)) < 1e-8,
          max(abs(tax_outcomes["revenue", ] - gov_other)) < 1e-8)

# Optional graphs in RStudio. Source lecture-figures.R, then try
# draw_tax_budget(), draw_fishing_wages(), draw_fish_consumption() or draw_extension_roots().
