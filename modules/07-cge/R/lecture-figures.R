# Module 7 diagrams for the cooking-show example.
# Run cooking-show.R, then source this file and try draw_teaching_firm().
# For slides 35 and 36, run section 1 of cooking-show-extensions.R first,
# then call draw_input_demand() and draw_wage_bids().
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

# Display the solved SAM in the same account order at each stage. The first
# two rows and columns are industries. Keep their diagonal zeros visible.
show_teaching_sam <- function(payments, digits = 3) {
  totals <- sam_totals(payments)
  cells <- matrix(sprintf("%.*f", digits, totals), nrow(totals), dimnames = dimnames(totals))
  cells[is.na(totals) | totals == 0] <- ""
  cells[1, 1] <- cells[2, 2] <- "0"
  for (i in 1:2) {
    j <- 3 - i
    cells[i, j] <- paste0('<span class="input-payment"><strong>', cells[i, j], '</strong></span>')
  }
  if (nrow(payments) > 5) {
    # Highlight the two payments involving the newly added account.
    k <- nrow(payments)
    for (pos in list(c(1, k), c(k, 5))) {
      i <- pos[1]
      j <- pos[2]
      cells[i, j] <- paste0('<span class="new-payment"><strong>', cells[i, j], '</strong></span>')
    }
  }
  knitr::kable(cbind(rownames(cells), cells), row.names = FALSE, format = "html",
               col.names = c("Recipient ↓<br>Payer →", colnames(cells)),
               align = c("l", rep("r", ncol(cells))), escape = FALSE)
}

# Two-sector diagrams. Source cooking-show.R for the benchmark and taste shock.
# The intermediate, school and trade diagrams also use cooking-show-extensions.R.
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

draw_teaching_compensation <- function() {
  # Hold post-show tastes fixed. At long-run prices both goods cost one.
  short_fish <- after_show[["fish_home"]]
  short_other <- after_show[["other_home"]]
  # Zoom in on C, H and B so the parallel budgets are visibly separate.
  fish <- seq(30.5, 36, length.out = 400)
  same_utility <- short_other * (short_fish / fish)^(alpha_after / (1 - alpha_after))
  min_cost <- after_show[["income"]] / after_show[["fish_price"]]^alpha_after
  compensated <- purchases(alpha_after, min_cost, fish_price = 1)

  # The long-run equilibrium realizes the basket first desired at B.
  micro_axes(range(fish), c(64, 70), "Fish consumed", "Other good consumed",
             31:36, 64:70)
  full_budget <- sum(show_plan)
  abline(a = full_budget, b = -1, col = "#176b87", lwd = 2.5)
  lines(fish, same_utility, col = "#a04d26", lwd = 3)
  # Keep the dashed line visible close to the tangency at H.
  abline(a = min_cost, b = -1, col = "#374c58", lwd = 2.1, lty = 2)
  # The other good costs one, so the vertical gap at a fixed fish quantity is CV.
  at_fish <- 33.5
  arrows(at_fish, full_budget - at_fish, at_fish, min_cost - at_fish,
         length = .052, angle = 26, code = 3, lwd = 1.8)
  text(at_fish + .14, full_budget - at_fish + .23, sprintf("%.3f", full_budget - min_cost),
       pos = 4, offset = .02, font = 2, cex = 1.05)
  points(c(short_fish, compensated[["fish"]], show_plan[["fish"]]),
         c(short_other, compensated[["other"]], show_plan[["other"]]), pch = 19)
  text(short_fish - .14, short_other - .44, "C", font = 2, cex = 1.15)
  text(compensated[["fish"]] - .12, compensated[["other"]] - .32, "H", font = 2, cex = 1.15)
  text(show_plan[["fish"]] + .12, show_plan[["other"]] + .32, "B", font = 2, cex = 1.15)
  legend("topright", c("Long-run budget", "Reduced budget", "Short-run indifference curve"),
         col = c("#176b87", "#374c58", "#a04d26"), lty = c(1, 2, 1),
         lwd = 2.5, bty = "n", cex = .98)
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

draw_input_demand <- function() {
  # Hold the other firm's gross output at 80 and its output price at one.
  p <- seq(.66, 1.58, length.out = 250)
  z <- 80 * input_ratio(1, p, b_other)
  trial <- 80 * input_ratio(1, 1.21, b_other)
  micro_axes(c(7.5, 12.5), c(.62, 1.6), "Fish used to make 80 other goods",
             "Price per fish", c(8, round(trial, 2), 10, 11, 12), c(.8, 1, 1.21, 1.4, 1.6))
  segments(7.5, c(1, 1.21), 10, c(1, 1.21), col = "#819098", lty = 3)
  segments(trial, .62, trial, 1.21, lty = 3, col = "#819098")
  abline(v = 10, col = "#a04d26", lty = 2, lwd = 2.5)
  lines(z, p, lwd = 3, col = "#176b87")
  arrows(10, 1.21, trial + .06, 1.21, length = .085, lwd = 1.8)
  points(c(10, trial), c(1, 1.21), pch = 19)
  text(10.2, 1.48, "Fixed recipe", col = "#a04d26", pos = 4, offset = 0)
  text(8.05, 1.33, "CES", col = "#176b87", font = 2)
}

draw_wage_bids <- function() {
  # One labor guess. The price is both fishing revenue and a cost for O.
  price <- seq(.87, 1.33, length.out = 130)
  wages <- vapply(price, function(p) {
    firms <- firms_at(p, 33)
    c(firms$fish[["wage"]], firms$other[["wage"]])
  }, numeric(2))
  p <- wage_equalizing_fish_price(33)
  w <- firms_at(p, 33)$fish[["wage"]]
  micro_axes(range(price), c(.34, .70), "Trial fish price", "Wage offer",
             c(.9, 1, round(p, 3), 1.2, 1.3), c(.35, .43, round(w, 3), .6, .69))
  segments(p, .34, p, w, col = "#819098", lty = 3)
  segments(min(price), w, p, w, col = "#819098", lty = 3)
  lines(price, wages[1, ], lwd = 3, col = "#176b87")
  lines(price, wages[2, ], lwd = 3, lty = 2, col = "#a04d26")
  points(p, w, pch = 19)
  text(1.205, .65, "Fishing", col = "#176b87", font = 2)
  text(1.235, .455, "Other industry", col = "#a04d26", font = 2)
}

draw_school_budget <- function() {
  price <- with_inputs[["fish_price"]]
  income <- with_inputs[["income"]]
  tax <- at_input_prices[["tax"]]
  cooking_axes(c(30.6, 34.7), c(63.7, 68.7), "Household fish purchases", "Other goods purchased")
  abline(a = income, b = -price, col = "#176b87", lwd = 2.7)
  abline(a = income - tax, b = -price, col = "#a04d26", lty = 2, lwd = 2.7)
  before <- with_inputs[c("fish_home", "other_home")]
  taxed <- at_input_prices[c("fish_home", "other_home")]
  arrows(before[1], before[2], taxed[1], taxed[2], length = .09, lwd = 1.6)
  points(c(before[1], taxed[1]), c(before[2], taxed[2]), pch = 19)
  text(before[1] + .42, before[2] + .31, "Before tax", col = "#176b87")
  text(taxed[1] - .41, taxed[2] - .34, "With tax", col = "#a04d26")
}

draw_teaching_school <- function() {
  cases <- extension_stages[, c("with_inputs", "with_school")]
  uses <- cases[c("fish_home", "fish_input", "school"), , drop = FALSE]
  colors <- c("#176b87", "#a04d26", "#596a49")
  par(mar = c(3.4, 4.7, 1.4, 1), mgp = c(1.95, .48, 0), tcl = -.22,
      family = "sans", las = 1, fg = "#374c58", col.axis = "#263e4b")
  y <- as.numeric(barplot(uses, horiz = TRUE, space = .8, axes = FALSE,
                          col = colors, border = "white", xlim = c(0, 45), ylim = c(.55, 4.55),
                          names.arg = c("Inputs", "+ School"), xlab = "Fish per period"))
  axis(1, at = seq(0, 45, 5))
  for (i in seq_len(ncol(uses))) {
    positive <- uses[, i] > 0
    centers <- cumsum(uses[, i]) - uses[, i]/2
    labels <- c(sprintf("%.2f", uses[1:2, i]), "2")
    text(centers[positive], y[i], labels[positive], col = "white", font = 2, cex = .95)
  }
  legend("topleft", horiz = TRUE, bty = "n", cex = .93,
         fill = colors, legend = c("Household", "Other firm", "School"))
}

draw_teaching_trade <- function() {
  # Net domestic frontier for private use after intermediate and school demand.
  # At each allocation choose intermediates that maximize net output value.
  net <- function(s) c(s[["fish_output"]] - s[["fish_input"]] - s[["school"]],
                       s[["other_output"]] - s[["other_input"]])
  labor <- seq(28, 41, length.out = 180)
  frontier <- vapply(labor, function(L) net(school_allocation(L)), numeric(2))
  a <- net(with_trade)
  b <- with_trade[c("fish_home", "other_home")]
  cooking_axes(c(28, 36.5), c(60, 71), "Fish per period", "Other goods per period")
  lines(frontier[1, ], frontier[2, ], col = "#176b87", lwd = 3)
  arrows(a[1], a[2], b[1], a[2], length = .09, col = "#a04d26", lwd = 2)
  arrows(b[1], a[2], b[1], b[2], length = .09, col = "#a04d26", lwd = 2)
  points(c(a[1], b[1]), c(a[2], b[2]), pch = c(19, 17))
  text(a[1] + .2, a[2] + .48, "A", font = 2)
  text(b[1], b[2], "B", pos = 3, font = 2)
  text((a[1] + b[1])/2, a[2], "4 fish out", pos = 1, col = "#a04d26")
  text(b[1], (a[2] + b[2])/2, sprintf("%.3f in", with_trade[["imports"]]),
       pos = 2, col = "#a04d26")
  text(34.5, 68.4, "Net domestic", col = "#176b87")
  text(34.5, 67.5, "frontier", col = "#176b87")
}

draw_extension_roots <- function() {
  labor <- seq(31.5, 37, length.out = 180)
  inputs <- vapply(labor, input_gap, numeric(1))
  school <- vapply(labor, school_gap, numeric(1))
  trade <- vapply(labor, trade_gap, numeric(1))
  colors <- c("#176b87", "#a04d26", "#455661")
  cooking_axes(range(labor), c(-8.5, 8.5), "Workers allocated to fishing", "Fish supply minus all purchases")
  abline(h = 0, col = "#8b969c")
  lines(labor, inputs, lwd = 3, col = colors[1])
  lines(labor, school, lwd = 3, lty = 2, col = colors[2])
  lines(labor, trade, lwd = 3, lty = 4, col = colors[3])
  roots <- extension_stages["fish_labor", c("with_inputs", "with_school", "with_trade")]
  points(roots, rep(0, 3), pch = 19, col = colors)
  legend("topleft", sprintf("%s   %.2f", c("Inputs", "+ School", "+ Trade"), roots),
         lty = c(1, 2, 4), col = colors, lwd = 3, bty = "n", cex = .88)
}
