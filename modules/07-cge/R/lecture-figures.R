# Diagrams for the Module 7 slides and instructor board guide.
# Source fish-order.R in the same session first for the calibration and trials.

draw_food_isoquants <- function(full_stock = FALSE) {
  food_L0 <- labor0[["food"]]
  food_K0 <- capital0[["food"]]
  food_share <- theta[["food"]]
  # Double the rental only in the teaching diagram so the tangencies are distinct.
  diagram_rent <- 2
  diagram_wage <- 1
  v <- unit_cost(diagram_wage, diagram_rent, food_share, sigma_V)
  A_food <- c(L = food_L0, K = food_K0)
  B_food <- A_food * (v / c(diagram_wage, diagram_rent))^sigma_V
  full_stock_scale <- food_K0 / B_food[["K"]]
  C_food <- B_food * full_stock_scale

  # Food's CES isoquant in the SAM's factor units. q is output relative to 2023.
  # For sigma_V = 0.5, q = 1 / (share * L0/L + (1-share) * K0/K).
  stopifnot(sigma_V == .5)
  isoquant_K <- function(L, q) {
    food_K0 * (1 - food_share) / (1 / q - food_share * food_L0 / L)
  }
  labor_grid <- seq(112, 244, length.out = 450)
  iso_color <- "#176b87"
  rent_color <- "#a04d26"
  old_color <- "#586675"
  input_axes <- function() {
    par(mar = c(3.05, 3.8, .35, .55), mgp = c(1.95, .4, 0), tcl = -.22,
        las = 1, family = "sans", fg = "#405563", col.axis = "#263e4b",
        col.lab = "#263e4b", xaxs = "i", yaxs = "i")
    plot(NA, xlim = range(labor_grid), ylim = c(76, 163), type = "n", axes = FALSE,
         xlab = "Labor services (L)", ylab = "Capital services (K)")
    axis(1, at = seq(120, 240, 30))
    axis(2, at = seq(80, 160, 20))
    box(bty = "l")
  }
  isocost <- function(bundle, price_ratio, color, line_type = 1) {
    abline(a = bundle[["K"]] + price_ratio * bundle[["L"]], b = -price_ratio,
           col = color, lty = line_type, lwd = 2)
  }
  input_axes()
  if (!full_stock) {
    isocost(A_food, 1, old_color, 2)
    isocost(B_food, diagram_wage / diagram_rent, rent_color)
    lines(labor_grid, isoquant_K(labor_grid, 1), col = iso_color, lwd = 3)
    points(c(A_food["L"], B_food["L"]), c(A_food["K"], B_food["K"]), pch = 19)
    text(A_food["L"], A_food["K"], "A", pos = 4, offset = .6, font = 2)
    text(B_food["L"], B_food["K"], "B", pos = 3, offset = .45, font = 2)
    text(234, isoquant_K(234, 1), expression(Q[0]), pos = 3, col = iso_color)
    legend("topright", c("Original isocost  (w/r = 1)", "New isocost  (w/r = 0.5)"),
           col = c(old_color, rent_color), lty = c(2, 1), lwd = 2, bty = "n",
           seg.len = 1.8, cex = .95)
    return(invisible(NULL))
  }
  abline(h = food_K0, col = old_color, lty = 3, lwd = 2)
  text(154, food_K0 + 3.8, "Fixed capital stock", adj = 0, col = old_color)
  isocost(C_food, diagram_wage / diagram_rent, rent_color)
  lines(labor_grid, isoquant_K(labor_grid, 1), col = iso_color, lwd = 2)
  lines(labor_grid, isoquant_K(labor_grid, full_stock_scale), col = iso_color, lwd = 3)
  # The CES technology has constant returns. B and C use identical input proportions.
  direction <- C_food - B_food
  from <- B_food + .08 * direction
  to <- C_food - .10 * direction
  arrows(from["L"], from["K"], to["L"], to["K"], col = "#334957", length = .09, lwd = 1.6)
  points(c(B_food["L"], C_food["L"]), c(B_food["K"], C_food["K"]), pch = 19)
  text(B_food["L"], B_food["K"], "B", pos = 1, font = 2)
  text(C_food["L"], C_food["K"], "C", pos = 3, font = 2)
  text(234, isoquant_K(234, 1), expression(Q[0]), pos = 3, col = iso_color)
  text(234, isoquant_K(234, full_stock_scale), expression(Q[1]), pos = 3, col = iso_color)
}

# New trials are conditional on the prices and quantities named on each slide.
# Use the same line styles in print and on the projector.
micro_axes <- function(xlim, ylim, xlab, ylab, xticks, yticks) {
  par(mar = c(3.25, 4.55, .5, .55), mgp = c(1.95, .46, 0), tcl = -.25,
      xaxs = "i", yaxs = "i", family = "sans", las = 1,
      fg = "#405563", col.axis = "#263e4b", col.lab = "#263e4b")
  plot(NA, xlim = xlim, ylim = ylim, type = "n", axes = FALSE, xlab = xlab, ylab = "")
  axis(1, at = xticks)
  axis(2, at = yticks)
  mtext(ylab, side = 2, line = 3.15, las = 0)
  box(bty = "l")
}

draw_labor_market <- function() {
  # With rentals fixed, every industry's demand scales with w^(-sigma_V).
  wage_ppm <- seq(-100, 450, length.out = 240)
  wage <- 1 + wage_ppm / million
  old <- labor_supply * (wage^(-sigma_V) - 1)
  initial_demand <- sum(trial_labor)
  new <- initial_demand * wage^(-sigma_V) - labor_supply
  clearing_ppm <- million * ((initial_demand / labor_supply)^(1/sigma_V) - 1)
  excess <- initial_demand - labor_supply
  micro_axes(c(-1.12, 1.1), range(wage_ppm), "Labor use minus 2023 supply (trillion 2023 VND)",
             "Wage change (parts per million)", c(-1, -.5, 0, .5, 1), c(0, 100, 200, 300, 400))
  abline(v = 0, col = "#334957", lwd = 2.2)
  lines(old, wage_ppm, lty = 2, lwd = 2, col = "#586675")
  lines(new, wage_ppm, lwd = 2.8, col = "#176b87")
  segments(0, 0, excess, 0, lty = 3, lwd = 2)
  points(c(0, excess, 0), c(0, 0, clearing_ppm), pch = 19)
  text(0, 0, "A", pos = 2, font = 2)
  text(excess, 0, "B", pos = 4, font = 2)
  text(0, clearing_ppm, "C", pos = 4, font = 2)
  text(.035, 410, "Fixed supply", adj = 0)
  text(-.88, 250, expression(D[0]), col = "#586675")
  text(.51, 115, expression(D[1]), col = "#176b87")
}

draw_unit_cost <- function() {
  gap <- million * (trial_cost[["food"]] - 1)
  micro_axes(c(0, 1.15), c(-170, 1270), "Food output (2023 output = 1)",
             "Unit price or cost change (ppm)", c(0, .5, 1), c(0, 400, 800, 1200))
  abline(h = 0, col = "#586675", lty = 2, lwd = 2)
  abline(h = gap, col = "#176b87", lwd = 3)
  text(.035, gap + 95, "Unit cost at the higher rental", adj = 0, col = "#176b87")
  text(.035, 96, "Selling price at the trial guess", adj = 0, col = "#47545f")
  arrows(.87, 28, .87, gap - 28, code = 3, length = .08, col = "#944a2a")
  text(.84, gap/2, sprintf("%.0f ppm", gap), pos = 2, col = "#944a2a")
}

draw_household_choice <- function() {
  # All prices except domestic services remain one. The other 13 varieties can
  # therefore be aggregated in benchmark-price units. Scale Y_d0 to 100.
  p <- prices0
  p["services"] <- 1.5
  gov <- government_budget(p, x0)
  hh <- household_budget(p, 1, p0, gov$tax)
  scale <- 100 / sum(c0)
  share <- alpha[["services"]]
  bundle <- function(quantities) {
    services <- quantities[["services"]]
    other <- sum(quantities[names(quantities) != "services"])
    c(services = services, other = other) * scale
  }
  a <- bundle(c0)
  b <- bundle(hh$consumption)
  micro_axes(c(0, 105), c(0, 105), "Domestic services", "All other goods",
             seq(0, 100, 20), seq(0, 100, 20))
  abline(a = 100, b = -1, lty = 2, lwd = 2, col = "#586675")
  abline(a = scale * hh$disposable, b = -p[["services"]], lwd = 2.4, col = "#a04d26")
  services <- seq(6, 95, length.out = 300)
  for (point in list(a, b)) {
    other <- point["other"] * (point["services"]/services)^(share / (1 - share))
    lines(services, other, lwd = 2.5, col = "#176b87")
  }
  points(c(a[1], b[1]), c(a[2], b[2]), pch = 19)
  text(a[1], a[2], "A", pos = 3, font = 2)
  text(b[1], b[2], "B", pos = 2, font = 2)
  legend("topright", c("2023 budget", "Higher price and tax"),
         col = c("#586675", "#a04d26"), lty = c(2, 1), lwd = 2, bty = "n", cex = .9)
}

draw_food_shortfall <- function() {
  # Hold other prices, income, output and nonhousehold domestic uses fixed.
  # Household food demand is c0 / p_food. The order shifts total demand right.
  ppm <- seq(-3, 7.5, length.out = 300)
  buyers <- million * c0[["food"]] * (1/(1 + ppm/million) - 1)
  shipment <- million * order
  micro_axes(c(-2900, 8400), range(ppm), "Food volume change (million 2023 VND)",
             "Food price change (ppm)", c(-2000, 0, 2500, 5200, 8000), c(-2, 0, 2, 4, 6))
  abline(v = 0, lwd = 2, col = "#334957")
  lines(buyers, ppm, lty = 2, lwd = 2, col = "#586675")
  lines(buyers + shipment, ppm, lwd = 2.8, col = "#176b87")
  arrows(120, 0, shipment - 120, 0, code = 3, length = .085, col = "#a04d26", lwd = 2)
  points(c(0, shipment), c(0, 0), pch = 19)
  text(shipment/2, -.7, "5,200", col = "#a04d26")
  text(180, 6.85, "Output at trial prices", adj = 0)
  text(-1900, 1.5, expression(D[0]), pos = 2, col = "#586675")
  text(6900, -1.55, expression(D[1]), pos = 4, col = "#176b87")
}

draw_sourcing_choice <- function() {
  # Compare the SAME composite amount before allowing food output to change.
  d0 <- domestic_use0["ag", "food"]
  m0 <- imported_use0["m_ag", "food"]
  share_d <- d0 / (d0 + m0)
  p_d <- .5
  composite_cost <- unit_cost(p_d, 1, share_d, 1)
  d1 <- d0 * composite_cost / p_d
  m1 <- m0 * composite_cost
  micro_axes(c(770, 875), c(10, 99), "Domestic agriculture (D)", "Imported agriculture (M)",
             seq(780, 860, 20), seq(20, 80, 20))
  segments(d0, m0, d0, 99, lwd = 2.6, col = "#586675", lty = 2)
  segments(d0, m0, 875, m0, lwd = 2.6, col = "#586675", lty = 2)
  domestic <- seq(770, 875, length.out = 300)
  imported <- m0 * (d0 / domestic)^(share_d / (1 - share_d))
  lines(domestic, imported, col = "#176b87", lwd = 2.8)
  # Compare the cost of A and B at the same new input prices.
  abline(a = m0 + p_d * d0, b = -p_d, col = "#a04d26", lty = 3, lwd = 1.8)
  abline(a = m1 + p_d * d1, b = -p_d, col = "#a04d26", lwd = 1.8)
  points(c(d0, d1), c(m0, m1), pch = 19)
  text(d0, m0, "A", pos = 4, offset = .55, font = 2)
  text(d1, m1, "B", pos = 3, font = 2)
  text(848, m0 + 5, "Fixed recipe", col = "#586675")
  text(866, 24, "Switching", col = "#176b87")
  text(782, m1 + p_d * (d1 - 782) - 7, "Isocost", col = "#a04d26")
}

# Two-sector diagrams. Source cooking-show.R for the benchmark and taste shock.
# The trade and school diagrams also use cooking-show-extensions.R.
# Draw every tangent from the same prices and bundles used in the R exercise.
cooking_axes <- function(xlim, ylim, xlab, ylab) {
  par(mar = c(3.2, 3.65, .45, .4), mgp = c(1.95, .48, 0), tcl = -.24,
      family = "sans", las = 1, xaxs = "i", yaxs = "i", bty = "l",
      fg = "#374c58", col.axis = "#263e4b", col.lab = "#263e4b")
  plot(NA, xlim = xlim, ylim = ylim, type = "n", xlab = xlab, ylab = ylab)
}

draw_teaching_firm <- function(after = FALSE) {
  # Invert Q = 2LK/(L+K) to trace the isoquant as K(L).
  labor <- seq(19, 52, length.out = 350)
  isoquant <- function(q) q * labor / (2 * labor - q)
  q0 <- before_show[["fish_output"]]
  cooking_axes(c(19, 51), c(16, 48), "Fish labor (L)", "Fish capital (K)")
  if (!after) {
    abline(a = 67.5, b = -1, col = "#926849", lty = 3, lwd = 2)
    points(22.5, 45, pch = 1, cex = 1.1)
    text(22.5, 45, "Cost 33.75", pos = 4)
  } else {
    abline(h = fish_capital, lty = 3, col = "#586675", lwd = 2)
    text(43, 31.5, "Capital stock")
    labor1 <- after_show[["fish_labor"]]
    ratio <- after_show[["wage"]] / after_show[["fish_rent"]]
    abline(a = fish_capital + ratio * labor1, b = -ratio, col = "#a04d26", lwd = 2)
    lines(labor, isoquant(after_show[["fish_output"]]), col = "#a04d26", lwd = 3)
    points(labor1, fish_capital, pch = 19)
    text(labor1, fish_capital, "C", pos = 3, font = 2)
  }
  abline(a = 60, b = -1, col = "#586675", lty = 2, lwd = 2)
  lines(labor, isoquant(q0), col = "#176b87", lwd = 3)
  points(30, 30, pch = 19)
  text(30, 30, "A", pos = 2, font = 2)
  text(45, 21.2, "30 fish", col = "#176b87")
  if (after) text(45, 26.5, "31.55 fish", col = "#a04d26")
}

draw_teaching_household <- function(stage = c("original", "tastes", "clearing")) {
  stage <- match.arg(stage)
  fish <- seq(9, 70, length.out = 600)
  # Solve f^alpha * o^(1-alpha) = U(point) for o at each fish quantity.
  curve_through <- function(point, alpha, color) {
    other <- point[["other"]] * (point[["fish"]]/fish)^(alpha / (1 - alpha))
    lines(fish, other, col = color, lwd = 3)
  }
  if (stage == "original") {
    cooking_axes(c(0, 106), c(0, 108), "Fish consumed", "Other good consumed")
  } else {
    cooking_axes(c(18, 51), c(49, 84), "Fish consumed", "Other good consumed")
  }
  abline(a = 100, b = -1, lty = 2, lwd = 2, col = "#586675")
  if (stage != "clearing") {
    curve_through(old_plan, .30, "#176b87")
    points(30, 70, pch = 19)
    text(30, 70, "A", pos = 2, font = 2)
  }
  if (stage != "original") {
    if (stage == "tastes") curve_through(show_plan, .35, "#a04d26")
    points(35, 65, pch = 19)
    text(35, 65, "B", pos = 4, font = 2)
  }
  if (stage == "clearing") {
    fish1 <- after_show[["fish_home"]]
    other1 <- after_show[["other_home"]]
    abline(a = after_show[["income"]], b = -after_show[["fish_price"]],
           lty = 4, col = "#334957", lwd = 2)
    curve_through(c(fish = fish1, other = other1), .35, "#176b87")
    points(fish1, other1, pch = 19)
    text(fish1, other1, "C", pos = 3, font = 2)
  }
  if (stage == "original") {
    legend("topright", c("Budget", "Indifference curve"), lty = c(2, 1),
           col = c("#586675", "#176b87"), lwd = 2, bty = "n", cex = .85)
  } else if (stage == "tastes") {
    legend("topright", c("Same budget", "Original tastes", "New tastes"), lty = c(2, 1, 1),
           col = c("#586675", "#176b87", "#a04d26"), lwd = 2, bty = "n", cex = .85)
  } else {
    legend("topright", c("Old budget", "New budget", "Indifference curve"), lty = c(2, 4, 1),
           col = c("#586675", "#334957", "#176b87"), lwd = 2, bty = "n", cex = .85)
  }
}

draw_teaching_fish_market <- function() {
  # Each labor allocation implies a relative price, output and household income.
  # At that price, change tastes alone to trace the two demand schedules.
  fish_labor <- seq(23, 38, length.out = 300)
  trial <- vapply(fish_labor, allocation, before_show, alpha = alpha_after)
  price <- trial["fish_price", ]
  old_demand <- alpha_before * trial["income", ] / price
  old_price <- before_show[["fish_price"]]
  new_price <- after_show[["fish_price"]]
  a <- before_show[["fish_output"]]
  b <- show_plan[["fish"]]
  c_fish <- after_show[["fish_output"]]

  micro_axes(c(24, 42), c(.76, 1.4), "Fish per period", "Price (other goods per fish)",
             c(25, 30, 35, 40), c(.8, old_price, round(new_price, 3), 1.4))
  segments(24, c(old_price, new_price), c(a, c_fish), c(old_price, new_price),
           col = "#819098", lty = 3)
  lines(trial["fish_output", ], price, col = "#374c58", lwd = 2.7)
  lines(old_demand, price, col = "#176b87", lwd = 2.7, lty = 2)
  lines(trial["fish_home", ], price, col = "#a04d26", lwd = 2.7)
  arrows(a + .15, old_price, b - .18, old_price, length = .09, lwd = 2)
  points(c(a, b, c_fish), c(old_price, old_price, new_price), pch = 19)
  text(c(a, b, c_fish), c(old_price, old_price, new_price), c("A", "B", "C"),
       pos = c(2, 4, 4), font = 2)
  legend("topright", c("Supply", "Demand before", "Demand after"), bty = "n",
         lty = c(1, 2, 1), lwd = 2.7, col = c("#374c58", "#176b87", "#a04d26"))
}

draw_teaching_labor <- function() {
  fish <- seq(22, 43, length.out = 350)
  cooking_axes(range(fish), c(.38, .67), "Workers in fish (100 in total)", "Wage in other goods")
  bids <- mp_labor(fish, fish_capital)
  lines(fish, bids, col = "#586675", lty = 2, lwd = 2)
  lines(fish, after_show[["fish_price"]] * bids, col = "#176b87", lwd = 3)
  lines(fish, mp_labor(workers - fish, other_capital), col = "#a04d26", lwd = 3)
  points(c(30, after_show[["fish_labor"]]), c(.5, after_show[["wage"]]), pch = 19)
  text(30, .5, "A", pos = 1, font = 2)
  text(after_show[["fish_labor"]], after_show[["wage"]], "C", pos = 3, font = 2)
  legend("topright", c("Fish, old price", "Fish, new price", "Other industry"),
         col = c("#586675", "#176b87", "#a04d26"), lty = c(2, 1, 1),
         lwd = 2, cex = .88, bty = "n")
}

draw_teaching_boat_rental <- function() {
  boats <- seq(22, 40, length.out = 200)
  bid <- function(equilibrium, boats) {
    equilibrium[["fish_price"]] * mp_capital(equilibrium[["fish_labor"]], boats)
  }
  rents <- c(before_show[["fish_rent"]], after_show[["fish_rent"]])
  micro_axes(range(boats), c(.32, .86), "Fishing boats", "Rental per boat (other goods)",
             c(22, 26, 30, 34, 38), c(.35, .5, round(rents[2], 3), .80))
  abline(v = fish_capital, col = "#374c58", lwd = 2)
  text(fish_capital + .35, .838, "Fixed fleet", adj = 0)
  segments(min(boats), rents, fish_capital, rents, col = "#819098", lty = 3)
  lines(boats, bid(before_show, boats), col = "#586675", lty = 2, lwd = 2)
  lines(boats, bid(after_show, boats), col = "#176b87", lwd = 3)
  text(36, bid(before_show, 36) - .032, "Demand before show", pos = 1, col = "#586675")
  text(36, bid(after_show, 36) + .032, "Demand after show", pos = 3, col = "#176b87")
  points(rep(fish_capital, 2), rents, pch = 19)
  text(fish_capital + .3, rents + .02, c("A", "C"), adj = 0, font = 2)
}

draw_origin_choices <- function() {
  cooking_axes(c(0, 11), c(0, 11), "Domestic units", "Imported units")
  # Two technologies scaled to give 10 usable units at (5, 5).
  domestic <- seq(2.2, 10.7, length.out = 250)
  segments(0, 10, 10, 0, lwd = 3, col = "#176b87")
  lines(domestic, 25 / domestic, lwd = 3, lty = 2, col = "#a04d26")
  points(5, 5, pch = 19)
  text(5, 5, "(5, 5)", pos = 2, offset = .65)
  text(7.7, 3.8, "CES example", pos = 4, col = "#914522", cex = .95)
  text(6.4, 1.5, "One for one", col = "#176b87", cex = .95)
}

draw_school_budget <- function() {
  price <- with_trade[["fish_price"]]
  income <- with_trade[["income"]]
  tax <- at_trade_prices[["tax"]]
  cooking_axes(c(26.5, 30.7), c(67.4, 75.3), "Household fish purchases", "Other goods purchased")
  abline(a = income, b = -price, col = "#176b87", lwd = 2.7)
  abline(a = income - tax, b = -price, col = "#a04d26", lty = 2, lwd = 2.7)
  before <- with_trade[c("fish_home", "other_home")]
  taxed <- at_trade_prices[c("fish_home", "other_home")]
  arrows(before[1], before[2], taxed[1], taxed[2], length = .09, lwd = 1.6)
  points(c(before[1], taxed[1]), c(before[2], taxed[2]), pch = 19)
  text(before[1], before[2], "Before tax", pos = 3)
  text(taxed[1], taxed[2], "With tax", pos = 1)
}

draw_extension_roots <- function() {
  labor <- seq(32.5, 38.6, length.out = 160)
  closed <- vapply(labor, fish_gap, numeric(1), alpha = alpha_after)
  trade <- vapply(labor, trade_gap, numeric(1))
  school <- vapply(labor, school_gap, numeric(1))
  colors <- c("#176b87", "#a04d26", "#455661")
  cooking_axes(range(labor), c(-7.2, 7.2), "Workers allocated to fish", "Fish supply minus all purchases")
  abline(h = 0, col = "#8b969c")
  lines(labor, closed, lwd = 3, col = colors[1])
  lines(labor, trade, lwd = 3, lty = 2, col = colors[2])
  lines(labor, school, lwd = 3, lty = 4, col = colors[3])
  roots <- extension_stages["fish_labor", ]
  points(roots, rep(0, 3), pch = 19, col = colors)
  text(roots, rep(0, 3), sprintf("%.2f", roots), pos = c(3, 3, 1), offset = .7, col = colors)
  legend("topleft", c("Closed", "With trade", "With school"), lty = c(1, 2, 4),
         col = colors, lwd = 3, bty = "n", cex = .9)
}

draw_teaching_trade <- function() {
  # Each point on the production frontier assigns all 100 workers.
  fish_workers <- seq(15, 55, length.out = 400)
  cooking_axes(c(25, 37), c(62, 76), "Fish per period", "Other goods per period")
  lines(output(fish_workers, fish_capital), output(workers - fish_workers, other_capital),
        col = "#176b87", lwd = 3)
  qf <- with_trade[["fish_output"]]
  qo <- with_trade[["other_output"]]
  f <- with_trade[["fish_home"]]
  o <- with_trade[["other_home"]]
  arrows(qf, qo, f, qo, length = .09, col = "#a04d26", lwd = 2)
  arrows(f, qo, f, o, length = .09, col = "#a04d26", lwd = 2)
  points(c(qf, f), c(qo, o), pch = c(19, 17))
  text(qf, qo, "Produced", pos = 4)
  text(f, o, "Consumed", pos = 3)
  text((qf + f)/2, qo, "4 fish out", pos = 1, col = "#a04d26")
  text(f, (qo + o)/2, "5.37 in", pos = 2, col = "#a04d26")
  text(34.7, 63.8, "Frontier", col = "#176b87")
}

draw_teaching_school <- function() {
  # Every fish goes to exactly one buyer. Totals are domestic production.
  cases <- extension_stages[, c("with_trade", "with_school")]
  uses <- cases[c("fish_home", "exports", "school"), , drop = FALSE]
  colors <- c("#176b87", "#a04d26", "#596a49")
  par(mar = c(3.5, 4.7, 1.7, 1), mgp = c(1.95, .48, 0), tcl = -.22,
      family = "sans", las = 1, fg = "#374c58", col.axis = "#263e4b")
  y <- as.numeric(barplot(uses, horiz = TRUE, space = .8, axes = FALSE,
                          col = colors, border = "white", xlim = c(0, 35), ylim = c(.55, 4.55),
                          names.arg = c("Trade", "+ School"), xlab = "Fish per period"))
  axis(1, at = seq(0, 35, 5))
  for (i in seq_len(ncol(uses))) {
    positive <- uses[, i] > 0
    centers <- cumsum(uses[, i]) - uses[, i]/2
    labels <- c(sprintf("%.2f", uses[1, i]), "4", "2")
    text(centers[positive], y[i], labels[positive], col = "white", font = 2, cex = .95)
  }
  legend("topleft", horiz = TRUE, bty = "n", cex = .93,
         fill = colors, legend = c("Household", "Exports", "School"))
}
