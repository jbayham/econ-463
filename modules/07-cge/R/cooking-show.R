# Module 7 | The cooking show, slides 8–21
# Run the four sections in order. Two industries share 100 workers. One
# household owns the labor and equipment and buys both goods each period.
# Prices, wages and rentals are measured in units of the other good (p_O = 1).

# 1. How much can each firm produce? ----
workers <- 100
fish_capital <- 30
other_capital <- 70
inc <- 100

# Both firms use CES production with equal weights and elasticity 0.5.
# The marginal products tell us what one more worker or unit of equipment adds.
output <- function(labor, capital) 2 * labor * capital / (labor + capital)
mp_labor <- function(labor, capital) 2 * (capital / (labor + capital))^2
mp_capital <- function(labor, capital) 2 * (labor / (labor + capital))^2
print(c(fish = output(30, fish_capital), other = output(70, other_capital)))

# 2. What changes when the cooking show airs? ----
# The Cobb–Douglas household spends share alpha of its income on fish.
purchases <- function(alpha, income, fish_price) {
  c(fish = alpha * income / fish_price, 
    other = (1 - alpha) * income)
}

alpha_before <- .30
alpha_after <- .35
old_plan <- purchases(alpha = alpha_before, income = inc, fish_price = 1)
show_plan <- purchases(alpha = alpha_after, income = inc, fish_price = 1)
print(rbind(old_plan, show_plan))  # Still only 30 fish on offer. How many more are wanted?

# 3. Try a fish labor allocation and measure the shortage ----
allocation <- function(fish_labor, alpha) {
  # If fish hires one more worker, the other industry loses one.
  other_labor <- workers - fish_labor
  fish_output <- output(fish_labor, fish_capital)
  other_output <- output(other_labor, other_capital)

  # The other firm offers w = p_O * MP_L. What fish price lets fish match it?
  wage <- mp_labor(other_labor, other_capital)
  fish_price <- wage / mp_labor(fish_labor, fish_capital)

  # Each firm also pays the household for its industry-specific equipment.
  fish_rent <- fish_price * mp_capital(fish_labor, fish_capital)
  other_rent <- mp_capital(other_labor, other_capital) #price is normalized to 1
  income <- wage * workers + fish_rent * fish_capital + other_rent * other_capital
  basket <- purchases(alpha, income, fish_price)

  c(fish_labor = fish_labor, 
    other_labor = other_labor, 
    wage = wage,
    fish_price = fish_price, 
    fish_rent = fish_rent, 
    other_rent = other_rent,
    income = income, 
    fish_output = fish_output, 
    other_output = other_output,
    fish_home = basket[["fish"]], 
    other_home = basket[["other"]])
}

# A negative gap means the household wants more fish than firms produce.
fish_gap <- function(fish_labor, alpha) {
  s <- allocation(fish_labor, alpha)
  s[["fish_output"]] - s[["fish_home"]]
}
at_old_prices <- allocation(30, alpha_after)
at_35_workers <- allocation(35, alpha_after)
trial_plans <- rbind(at_old_prices, at_35_workers)
print(round(trial_plans[, c("fish_labor", "fish_price", "fish_output", "fish_home")], 3))
print(c(gap_at_30_workers = fish_gap(30, alpha_after),
        gap_at_35_workers = fish_gap(35, alpha_after)))
# The sign changes. Somewhere between these guesses every fish finds a buyer.
# Try the midpoint. Which half of [30, 35] still contains the crossing?
print(fish_gap(32.5, alpha_after))

# 4. Solve the two equilibria and check the markets ----
equilibrium <- function(alpha) {
  fish_labor <- uniroot(fish_gap, c(0, workers), alpha = alpha, tol = 1e-11)$root
  s <- allocation(fish_labor, alpha)
  
  # We solved the fish market. Check the other good and the household budget too.
  stopifnot(abs(s[["fish_output"]] - s[["fish_home"]]) < 1e-8,
            abs(s[["other_output"]] - s[["other_home"]]) < 1e-8,
            abs(s[["fish_price"]] * s[["fish_home"]] + s[["other_home"]] - s[["income"]]) < 1e-8)
  s
}
before_show <- equilibrium(alpha_before)
after_show <- equilibrium(alpha_after)

# Read across one row at a time. Only the outside columns are equilibria.
# In the middle, prices and production are still at their benchmark levels.
stages <- cbind(before_show, at_old_prices, after_show)
print(round(stages, 3))

# In RStudio run plot_fish_gap() to see what uniroot solved.
plot_fish_gap <- function() {
  labor <- seq(29.5, 35.7, length.out = 160)
  gap <- vapply(labor, fish_gap, numeric(1), alpha = alpha_after)
  op <- par(mar = c(3.4, 3.9, .5, .6), mgp = c(2.1, .5, 0), las = 1, family = "sans")
  on.exit(par(op))
  plot(labor, gap, type = "l", lwd = 3, col = "#176b87", bty = "l",
       xlab = "Workers allocated to fish", ylab = "Supply minus demand (fish per period)")
  abline(h = 0, col = "#52616b", lty = 2)
  guesses <- c(30, 32.5, 35)
  gaps <- vapply(guesses, fish_gap, numeric(1), alpha = alpha_after)
  points(guesses, gaps, pch = 16, col = "#176b87")
  text(guesses, gaps, sprintf("%+.2f", gaps), pos = c(4, 1, 2))
  root <- after_show[["fish_labor"]]
  points(root, 0, pch = 19, col = "#a04d26", cex = 1.3)
  text(root, .55, sprintf("Root at %.2f", root), pos = 2, col = "#914522", font = 2)
}
