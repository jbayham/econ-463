# The Vietnam fish order | ECON 463, Module 7
# Open this file in RStudio. Use its outline to find the section on the slide.
# Run the numbered sections in order. Select a section and run it, or step
# through its expressions. Pause at the printed comparison before moving on.
# Base R only. Start in the course root, Module 7 folder, or its R/ folder.
# You can also source the whole file to reproduce the reader's results.

# 1. Price the order ----
# Two economies in the same year: one receives this additional order, one does
# not. The buyer fixes kilograms. Only the conversion uses the 2023 price.
weekly_kg <- 1000
annual_kg <- weekly_kg * 52
benchmark_vnd_per_kg <- 100000                   # illustrative producer price
order <- annual_kg * benchmark_vnd_per_kg / 1e12 # annual trillion 2023 VND
million <- 1e6                                  # trillion VND to million VND
print(c(annual_kg = annual_kg, order_million_VND = order * million))

# 2. Read the SAM and recall open IO ----
# Open the same CSV in Excel. Rows receive payments and columns make payments.
filename <- "vietnam-2023-teaching-sam.csv"
paths <- file.path(c("data", "modules/07-cge/data", "../data"), filename)
if (!any(file.exists(paths))) stop("Start in the course root, Module 7, or its R/ folder.")
csv <- paths[file.exists(paths)][1]
sam <- as.matrix(read.csv(csv, row.names = 1, check.names = FALSE))
print(sam[c("ag", "m_ag", "labor"), "food"])      # read down the processor's column
print(sam["household", "labor"])                 # where do all industries' wages go?
print(range(rowSums(sam) - colSums(sam)))        # receipts less payments, every account
stopifnot(identical(rownames(sam), colnames(sam)),
          max(abs(rowSums(sam) - colSums(sam))) < 1e-9)

sectors <- c("ag", "mine_util", "food", "other_mfg", "construction", "trade_transport", "services")
n <- length(sectors)
imports <- paste0("m_", sectors)
goods <- c(sectors, imports)
x0 <- rowSums(sam[sectors, ])                    # sales to ALL buyers at 2023 prices
A <- sweep(sam[sectors, sectors], 2, x0, "/")     # domestic inputs per unit of output
B <- sweep(sam[imports, sectors], 2, x0, "/")     # imported inputs per unit of output
shock <- setNames(numeric(n), sectors)
shock["food"] <- order                           # raw fish enters via the supplier rounds
first_round <- drop(A %*% shock)
io <- drop(solve(diag(n) - A, shock))
print(round(c(first_farm_order = unname(first_round["ag"]),
              second_farm_order = unname(drop(A %*% first_round)["ag"]),
              all_domestic_output = sum(io)) * million, 1))
stopifnot(max(abs(io - A %*% io - shock)) < 1e-12)

# 3. Sector capital and output ----
# At benchmark prices of one, factor payments also measure factor quantities.
# Capital (including land services) stays with its industry for the year.
labor0 <- sam["labor", sectors]
capital0 <- sam["capital_land", sectors]
va <- (labor0 + capital0) / x0                  # value-added cost per unit at benchmark
theta <- labor0 / (labor0 + capital0)           # labor's share within value added
p0 <- setNames(rep(1, n), sectors)
prices0 <- setNames(rep(1, length(goods)), goods)
sigma_V <- 0.5  # labor-capital elasticity, Giesecke & Tran (2009), p. 197 n. 17

# Minimum unit cost with two inputs. Benchmark shares weight the two prices.
# sigma = 0 fixes the recipe; sigma = 1 is the Cobb-Douglas limit.
unit_cost <- function(p1, p2, share1, sigma) {
  if (sigma == 1) return(p1^share1 * p2^(1 - share1))
  (share1 * p1^(1 - sigma) + (1 - share1) * p2^(1 - sigma))^(1 / (1 - sigma))
}
production <- function(wage, rent, sigma_va) {
  pv <- unit_cost(wage, rent, theta, sigma_va)
  # Set capital demanded equal to capital0 in each industry and solve for x.
  x <- x0 * (rent / pv)^sigma_va
  list(pv = pv, x = x)
}
# Try a 1% higher food rental while the wage and other rentals stay at one.
# This is a trial price, not yet a solution to the fish order.
trial_rent <- p0
trial_rent["food"] <- 1.01
trial_firm <- production(1, trial_rent, sigma_V)
print(cbind(benchmark = x0, trial = trial_firm$x)[c("food", "services"), ])

# 4. National labor market ----
# With capital fixed, firms want more labor when their rental rises relative
# to the common wage. The wage must reconcile these demands with national supply.
labor_demand <- function(wage, rent, sigma_va) {
  labor0 * (rent / wage)^sigma_va
}
labor_supply <- sum(labor0)
trial_labor <- labor_demand(1, trial_rent, sigma_V)
print(c(food_extra = unname(trial_labor["food"] - labor0["food"]),
        national_excess = sum(trial_labor) - labor_supply))
# Can other firms release that labor if the wage changes? Keep rentals fixed.
print(c(excess_at_higher_wage = sum(labor_demand(1.01, trial_rent, sigma_V)) - labor_supply))

# 5. Inputs and the producer price ----
unit_tax <- sam["government", sectors] / x0
# Start with one unit of each industry's output. Only the ag/m_ag pair for
# food can change proportions, and only in the switching experiment (section 12).
input_recipe <- function(p, sigma_source) {
  d <- A
  m <- B
  farm_d <- A["ag", "food"]
  farm_m <- B["m_ag", "food"]
  share_d <- farm_d / (farm_d + farm_m)
  farm_cost <- unit_cost(p["ag"], 1, share_d, sigma_source)
  d["ag", "food"] <- farm_d * (farm_cost / p["ag"])^sigma_source
  m["m_ag", "food"] <- farm_m * farm_cost^sigma_source
  list(domestic = d, imported = m)
}
production_cost <- function(p, recipe, pv) {
  domestic_cost <- drop(crossprod(recipe$domestic, p))
  import_cost <- colSums(recipe$imported)        # all import prices are one
  domestic_cost + import_cost + unit_tax + va * pv
}
# Does the benchmark selling price cover unit cost at the trial food rental?
recipe0 <- input_recipe(p0, 0)
trial_cost <- production_cost(p0, recipe0, trial_firm$pv)
print(cbind(price = p0, unit_cost = trial_cost)[c("food", "services"), ])

# 6. Government budget ----
public <- sam[goods, "government"]
formation <- sam[goods, "formation"]            # fixed quantities, financed by government
export_tax <- sam["government", "abroad"]       # fixed wedge on original foreign deliveries
government_budget <- function(prices, x) {
  purchases <- sum(prices * (public + formation))
  other_tax <- sum(unit_tax * x) + export_tax
  list(purchases = purchases, other_tax = other_tax, tax = purchases - other_tax)
}
# Price just domestic services 1% higher. Hold output at benchmark for this
# experiment. Which entry covers the higher bill for the fixed baskets?
trial_prices <- prices0
trial_prices["services"] <- 1.01
budget0 <- government_budget(prices0, x0)
trial_budget <- government_budget(trial_prices, x0)
print(round(cbind(benchmark = unlist(budget0), trial = unlist(trial_budget)), 3))

# 7. Household income and purchases ----
c0 <- sam[goods, "household"]
alpha <- c0 / sum(c0)                           # budget shares sum to one
transfer <- sam["household", "abroad"] - sam["abroad", "household"]
household_budget <- function(prices, wage, rent, tax) {
  disposable <- wage * labor_supply + sum(rent * capital0) + transfer - tax
  consumption <- alpha * disposable / prices   # price times quantity = share of income
  cpi <- exp(sum(alpha * log(prices)))          # product of prices raised to budget shares
  list(disposable = disposable, consumption = consumption, cpi = cpi,
       real_consumption = disposable / cpi, real_wage = wage / cpi)
}
# Carry the services price and tax from section 6 into the household budget.
# Factor incomes are still at benchmark. Compare its bill with what it buys.
trial_hh <- household_budget(trial_prices, 1, p0, trial_budget$tax)
print(cbind(benchmark = c0, trial_quantity = trial_hh$consumption)[c("services", "food"), ])
print(c(spending = sum(trial_prices * trial_hh$consumption), income = trial_hh$disposable))

# 8. Domestic goods markets ----
exports0 <- sam[goods, "abroad"]
export_order <- function(extra_food) {
  exports <- exports0
  exports["food"] <- exports["food"] + extra_food
  exports
}
goods_gap <- function(x, domestic_use, consumption, exports) {
  final <- consumption + public + formation + exports
  x - rowSums(domestic_use) - final[sectors]    # supply less every domestic or foreign use
}
# Reset ALL prices and decisions to 2023. Put the order in the food row.
# A negative entry means buyers want more than firms produce at this guess.
domestic_use0 <- sam[sectors, sectors]
gap_before <- goods_gap(x0, domestic_use0, c0, exports0)
gap_with_order <- goods_gap(x0, domestic_use0, c0, export_order(order))
print(round(cbind(before = gap_before, with_order = gap_with_order) * million, 1))

# 9. Foreign account and the price unit ----
# Every import price is one. Value all exports, including the original delivery
# basket, at the CURRENT prices. The net transfer stays at its benchmark value.
foreign_account <- function(prices, imported_use, consumption, exports) {
  final <- consumption + public + formation + exports
  imports_paid <- sum(imported_use) + sum(final[imports])
  exports_received <- sum(prices * exports) + export_tax
  list(imports_paid = imports_paid, exports_received = exports_received,
       external = imports_paid - exports_received - transfer)
}
# The old prices and purchases balance before the order. Keeping them all
# fixed as more fish leaves Vietnam creates a discrepancy. Check its sign.
imported_use0 <- sam[imports, sectors]
print(round(cbind(before = unlist(foreign_account(prices0, imported_use0, c0, exports0)),
                  with_order = unlist(foreign_account(prices0, imported_use0, c0,
                                                      export_order(order)))), 6))

# 10. Assemble the conditions and recover 2023 ----
# Each call evaluates one simultaneous guess. Capital clearing is already in x.
# The tax balances the public budget and household demand exhausts income.
economy <- function(log_prices, extra_food, sigma_source, sigma_va) {
  p <- setNames(exp(log_prices[seq_len(n)]), sectors)
  rent <- setNames(exp(log_prices[n + seq_len(n)]), sectors)
  wage <- unname(exp(log_prices[2*n + 1]))
  prices <- setNames(c(p, rep(1, n)), goods)

  # Sections 3–5: firms plan output and hiring, then price their inputs.
  firm <- production(wage, rent, sigma_va)
  labor <- labor_demand(wage, rent, sigma_va)
  recipe <- input_recipe(p, sigma_source)
  cost <- production_cost(p, recipe, firm$pv)
  domestic_use <- sweep(recipe$domestic, 2, firm$x, "*")
  imported_use <- sweep(recipe$imported, 2, firm$x, "*")

  # Sections 6–9: the tax determines household income. Combine all buyers'
  # orders, compare them with supply, and value trade at these same prices.
  gov <- government_budget(prices, firm$x)
  hh <- household_budget(prices, wage, rent, gov$tax)
  exports <- export_order(extra_food)
  sales_gap <- goods_gap(firm$x, domestic_use, hh$consumption, exports)
  foreign <- foreign_account(prices, imported_use, hh$consumption, exports)

  # Fifteen equations for fifteen log prices: seven unit-cost gaps, seven
  # goods gaps, one labor gap. Scaling puts the gaps on comparable scales.
  labor_gap <- sum(labor) - labor_supply
  eq <- c(setNames(log(p / cost), paste0("price_", sectors)),
          setNames(sales_gap / x0, paste0("goods_", sectors)),
          labor = labor_gap / labor_supply)
  # These levels have economic units. The foreign balance follows when all
  # domestic markets clear and both budgets balance; check it independently.
  checks <- c(food_goods = unname(sales_gap["food"]), labor = labor_gap,
              household = sum(prices * hh$consumption) - hh$disposable,
              government = gov$tax + gov$other_tax - gov$purchases, external = foreign$external)
  c(list(eq = eq, checks = checks, p = p, rent = rent, wage = wage, x = firm$x,
         labor = labor, domestic_use = domestic_use, imported_use = imported_use),
    hh, gov, foreign[c("imports_paid", "exports_received")])
}

# Numerical machinery: evaluate the gaps, approximate how each log price
# moves them, then update all prices together. Logs keep all prices positive.
run <- function(extra_food = 0, sigma_source = 0, sigma_va = 0.5,
                start = numeric(2*n + 1), trace = FALSE) {
  evaluate <- function(z) economy(z, extra_food, sigma_source, sigma_va)
  z <- start
  step <- diag(length(z)) * 1e-5
  for (iteration in 1:30) {
    result <- evaluate(z)
    largest_gap <- max(abs(result$eq))
    if (trace) cat(sprintf("  Price guess %d: largest scaled gap %.3g\n", iteration, largest_gap))
    if (largest_gap < 4e-15) {
      stopifnot(max(abs(result$checks)) < 1e-9)
      return(result)
    }
    jac <- vapply(seq_along(z), function(j)
      (evaluate(z + step[, j])$eq - evaluate(z - step[, j])$eq) / 2e-5,
      numeric(length(z)))
    z <- z - drop(solve(jac, result$eq))
  }
  stop("Equilibrium did not converge")
}

check_benchmark <- function(sigma) {
  b <- run(sigma_source = sigma, start = seq(-0.012, 0.014, length.out = 2*n + 1))
  stopifnot(max(abs(c(b$p, b$rent, b$wage, b$cpi) - 1)) < 1e-12,
            max(abs(b$x - x0), abs(b$labor - labor0), abs(b$consumption - c0)) < 1e-9)
  b
}
# With zero extra exports, deliberately start away from 2023 and solve back.
base <- check_benchmark(0)
base_switch <- check_benchmark(1)
benchmark_summary <- function(r) c(food_output = unname(r$x["food"]),
                                   household_spending = r$disposable,
                                   food_price_index = unname(r$p["food"]))
print(cbind(SAM = c(unname(x0["food"]), sum(c0), 1),
            fixed = benchmark_summary(base), switching = benchmark_summary(base_switch)), digits = 12)
print(signif(base$checks, 3))

# 11. Solve the fish order with fixed sourcing ----
# First ask which of the fifteen equations fails at the old prices. Then
# watch that initial discrepancy shrink as the solver adjusts prices together.
old_prices <- numeric(2*n + 1)                  # log(1) = 0 for every price
guess <- economy(old_prices, order, 0, sigma_V)
print(signif(guess$eq, 3))
fixed <- run(extra_food = order, sigma_source = 0, trace = TRUE)
print(signif(cbind(old_prices = guess$checks, equilibrium = fixed$checks), 3))

# Read the food row across buyers and the labor account across industries.
# All volume changes here are in million VND at 2023 prices or the 2023 wage.
print(round(million * c(output = unname(fixed$x["food"] - x0["food"]),
                        exports = order,
                        inputs = sum(fixed$domestic_use["food", ] - domestic_use0["food", ]),
                        household = unname(fixed$consumption["food"] - c0["food"])), 1))
print(round(million * (fixed$labor - labor0), 1))
print(round(million * c(money_income = fixed$disposable - sum(c0),
                        real_consumption = fixed$real_consumption - sum(c0)), 1))

# 12. Let food processors switch agricultural suppliers ----
# Keep the same order and endowments. At unit sourcing elasticity, a 1% rise in
# the domestic/import price ratio raises the desired import/domestic quantity
# ratio by 1%. The fixed recipe holds that quantity ratio at its initial value.
switching <- run(extra_food = order, sigma_source = 1)
print(c(domestic_ag_price = unname(switching$p["ag"]), import_price = 1), digits = 11)
# Pause here. Given those prices, which way should the physical import share move?
farm <- function(r) {
  d <- unname(r$domestic_use["ag", "food"])
  m <- unname(r$imported_use["m_ag", "food"])
  c(domestic = d, imported = m, volume_share = m/(m+d),
    spending_share = m/(m + unname(r$p["ag"])*d))
}
runs <- list(benchmark = base, benchmark_switch = base_switch, fixed = fixed, switching = switching)
print(round(million * cbind(fixed = farm(fixed)[1:2] - farm(base)[1:2],
                            switching = farm(switching)[1:2] - farm(base_switch)[1:2]), 1))
print(sapply(runs, function(r) 100 * farm(r)[c("volume_share", "spending_share")]), digits = 11)
outputs <- million * cbind(open_IO = io, fixed = fixed$x - x0, switching = switching$x - x0)
print(round(rbind(outputs, total = colSums(outputs)), 1))
print(round(million * c(fixed = fixed$real_consumption - base$real_consumption,
                        switching = switching$real_consumption - base_switch$real_consumption), 1))
trade <- function(r) c(imports = r$imports_paid, exports = r$exports_received,
                       transfer = transfer, balance = unname(r$checks["external"]))
print(round(sapply(runs, trade), 9), digits = 14)
print(signif(sapply(runs, function(r) r$checks), 3))

# Separate the receipts for the new shipment from repricing the original exports.
receipts_change <- function(r) {
  new_fish <- unname(order * r$p["food"])
  original_basket <- sum((r$p - 1) * exports0[sectors])
  c(new_fish = new_fish, original_basket = original_basket,
    total = r$exports_received - base$exports_received) * million
}
print(round(cbind(fixed = receipts_change(fixed), switching = receipts_change(switching)), 3))

# 13. Optional sensitivity and practice ----
indicators <- function(r) {
  f <- farm(r)
  f0 <- farm(base)
  c(farm_domestic_mn = unname(f["domestic"]-f0["domestic"])*million,
    farm_import_mn = unname(f["imported"]-f0["imported"])*million,
    farm_import_volume_pp = unname(f["volume_share"]-f0["volume_share"])*100,
    farm_import_spending_pp = unname(f["spending_share"]-f0["spending_share"])*100,
    food_household_mn = unname(r$consumption["food"]-c0["food"])*million,
    real_consumption_mn = (r$real_consumption - sum(c0))*million,
    disposable_mn = (r$disposable - sum(c0))*million,
    wage_ppm = (r$wage-1)*million, cpi_ppm = (r$cpi-1)*million,
    real_wage_ppm = (r$real_wage-1)*million, ag_price_ppm = unname(r$p["ag"]-1)*million,
    food_price_ppm = unname(r$p["food"]-1)*million)
}
# Change just one elasticity at a time. Which assumption can change the sign
# of imported farm orders? Read farm_import_mn across the columns.
print(signif(cbind(fixed = indicators(fixed), switching = indicators(switching),
                   source_half = indicators(run(order, 0.5)), source_three = indicators(run(order, 3)),
                   VA_one_fixed = indicators(run(order, 0, 1))), 8))

# Halve the shipment. Predict the output change before inspecting the result.
smaller <- run(extra_food = order/2, sigma_source = 1)
print(round(million * c(food = unname(smaller$x["food"] - x0["food"]),
                        real_consumption = smaller$real_consumption - sum(c0)), 1))
print(signif(smaller$checks, 3))
