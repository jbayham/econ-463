# Module 7 | Start from the closed economy solved in cooking-show.R.
# Run section 1 for trade, then section 2 for school meals. Keep post-show tastes.
# If starting fresh, load the base model from the course root, module or R folder.
if (!exists("after_show")) {
  paths <- file.path(c("R", ".", "modules/07-cge/R"), "cooking-show.R")
  if (!any(file.exists(paths))) stop("Run cooking-show.R first in this R session.")
  source(paths[file.exists(paths)][1], local = TRUE)
}

# 1. Trade: a foreign buyer orders four fish ----
# At each labor guess use the same firms, factor income and private demand.
# The buyer pays p_F per fish. Each unit of receipts buys one imported other good.
fish_exports <- 4
trade_allocation <- function(fish_labor) {
  s <- allocation(fish_labor, alpha_after)
  c(s, exports = fish_exports, imports = s[["fish_price"]] * fish_exports)
}
trade_gap <- function(fish_labor) {
  fish_gap(fish_labor, alpha_after) - fish_exports
}
# Pause at the closed-economy root. The foreign buyer now wants four more fish.
print(trade_gap(after_show[["fish_labor"]]))
trade_labor <- uniroot(trade_gap, c(0, workers), tol = 1e-11)$root
with_trade <- trade_allocation(trade_labor)
stopifnot(abs(trade_gap(trade_labor)) < 1e-8,
          abs(with_trade[["other_output"]] + with_trade[["imports"]] - with_trade[["other_home"]]) < 1e-8)
print(round(with_trade[c("fish_price", "fish_output", "fish_home", "exports", "imports")], 3))

# 2. Government: buy two more fish for school meals ----
# Keep the export contract. The school buys fish at the clearing price and
# collects the full bill from the household. Recalculate its private basket.
school_order <- 2
school_allocation <- function(fish_labor) {
  s <- trade_allocation(fish_labor)
  tax <- s[["fish_price"]] * school_order
  s[c("fish_home", "other_home")] <- purchases(alpha_after, s[["income"]] - tax, s[["fish_price"]])
  c(s, school = school_order, tax = tax)
}
school_gap <- function(fish_labor) {
  s <- school_allocation(fish_labor)
  s[["fish_output"]] - s[["fish_home"]] - s[["exports"]] - s[["school"]]
}
# Pause at the trade equilibrium before moving any workers. Taxing the household
# cuts its desired fish by 0.35 * 2 = 0.70, so the new shortage is 1.30 fish.
at_trade_prices <- school_allocation(trade_labor)
print(round(at_trade_prices[c("fish_price", "tax", "fish_home")], 3))
print(school_gap(trade_labor))
school_labor <- uniroot(school_gap, c(0, workers), tol = 1e-11)$root
with_school <- school_allocation(school_labor)
stopifnot(abs(school_gap(school_labor)) < 1e-8,
          abs(with_school[["other_output"]] + with_school[["imports"]] - with_school[["other_home"]]) < 1e-8,
          abs(with_school[["fish_price"]] * with_school[["fish_home"]] + with_school[["other_home"]] -
              (with_school[["income"]] - with_school[["tax"]])) < 1e-8)

# Compare the three uses of fish, starting from the post-show equilibrium.
extension_stages <- cbind(after_show = c(after_show, exports = 0, imports = 0, school = 0, tax = 0),
                          with_trade = c(with_trade, school = 0, tax = 0),
                          with_school)
print(round(extension_stages[c("fish_price", "fish_output", "fish_home", "exports", "school", "imports", "tax"), ], 3))
