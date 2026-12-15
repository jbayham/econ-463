# Module 7 diagrams for the cooking-show example.
# Run CGE-base.R, then source this file and try draw_teaching_firm().
# For slides 35 and 36, run CGE-intermediate.R before draw_input_demand() and draw_wage_bids().
# For the tax diagrams, run CGE-tax.R first.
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

# For each employment level, first reproduce the allocation in the lecture
# script. For the second curve, allow different wage offers and clear goods.
market_trials <- function(model) {
  labor_root <- switch(model, base = after_show, inputs = with_inputs,
                       A = with_fish_wage_tax, B = with_consumption_tax)[["fish_labor"]]
  labor <- sort(unique(c(seq(29, 37, by = .05), labor_root)))
  G <- if (model %in% c("A", "B")) gov_other else 0

  # Offer wages and buy inputs at a given producer price. Net supply is
  # what remains for households and government after intermediate use.
  at_price <- function(p, L) {
    if (model == "base") {
      netF <- output(L, fish_capital)
      netO <- output(workers - L, other_capital)
      wF <- p * mp_labor(L, fish_capital)
      wO <- mp_labor(workers - L, other_capital)
    } else {
      firms <- firm_outcomes_at_price(p, L)
      netF <- firms$fish[["gross"]] - firms$other[["input"]]
      netO <- firms$other[["gross"]] - firms$fish[["input"]]
      wF <- firms$fish[["wage"]]
      wO <- firms$other[["wage"]]
    }
    # Zero profit gives income even when the wages differ. Count the tax
    # once, either in disposable income (A) or in the buyer's price (B).
    Y <- p * netF + netO
    rate <- switch(model, A = G / (wF * L), B = G / (alpha_after * Y - G), 0)
    net_wage <- if (model == "A") wF - G / L else wF
    budget <- if (model == "A") Y - G else Y
    buyer <- if (model == "B") (1 + rate) * p else p
    home <- purchases(alpha_after, budget, buyer)
    f <- home[["fish"]]
    o <- home[["other"]]
    stopifnot(abs(p * (netF - f) + netO - o - G) < 1e-8,
              abs((wF - net_wage) * L + (buyer - p) * f - G) < 1e-8)
    list(p = p, wF = net_wage, wO = wO, netF = netF, netO = netO,
         f = f, other = o + G, rate = rate, buyer = buyer)
  }

  lapply(labor, function(L) {
    s <- switch(model, base = allocation(L, alpha_after), inputs = input_allocation(L),
                A = fish_wage_allocation(L), B = consumption_allocation(L))
    wages <- at_price(s[["fish_price"]], L)
    if (model == "base") {
      pG <- alpha_after / (1 - alpha_after) * wages$netO / wages$netF
    } else {
      # Both firms respond to the price, so recompute their purchases
      # inside this search as well as inside the usual wage search.
      fish_gap_at <- function(p) {
        d <- at_price(p, L)
        d$netF - d$f
      }
      pG <- uniroot(fish_gap_at, c(.55, 1.9), tol = 1e-12)$root
    }
    goods <- at_price(pG, L)
    stopifnot(abs(wages$wF - wages$wO) < 1e-8,
              abs(wages$f - s[["fish_home"]]) < 1e-8,
              abs(wages$other - G - s[["other_home"]]) < 1e-8,
              abs(goods$netF - goods$f) < 1e-8, abs(goods$netO - goods$other) < 1e-8,
              (abs(wages$p - goods$p) < 1e-8) == (L == labor_root))
    list(L = L, wages = wages, goods = goods)
  })
}

# Embed the R trials for offline use. Every graph has its own slider.
show_equilibrium <- function(model) {
  cases <- if (model == "tax") c("A", "B") else model
  data <- jsonlite::toJSON(setNames(lapply(cases, market_trials), cases),
                           digits = 10, auto_unbox = TRUE)
  widget <- readLines("assets/equilibrium.html", warn = FALSE, encoding = "UTF-8")
  widget <- gsub("@@MODEL@@", model, widget, fixed = TRUE)
  prefix <- if (model == "base") "" else paste0(model, "-")
  widget <- gsub("@@PREFIX@@", prefix, widget, fixed = TRUE)
  base <- model == "base"
  tax <- model == "tax"
  prior <- ""
  if (!base) {
    previous <- if (tax) with_inputs else after_show
    prior <- sprintf("<strong>%s, %.3f workers fish at a price of %.3f.</strong>",
                     if (tax) "Without tax" else "Without purchased inputs",
                     previous[["fish_labor"]], previous[["fish_price"]])
  }
  wage <- '<span class="math inline">\\(w_F-w_O\\)</span>'
  if (tax) {
    wage <- paste0('<span class="case-a math inline">\\(w_F^{\\mathrm{net}}-w_O\\)</span>',
                   '<span class="case-b">', wage, '</span>')
  }
  labels <- list(AXIS = if (tax) "Producer price in units of Other" else "Fish price in units of Other",
                 PRICE = if (tax) "Producer price" else "Fish price",
                 LABELY = if (base) 304 else 241, REF = if (base) "" else " (8)",
                 WAGE = wage, PRIOR = prior,
                 FISH = if (base) "Q_F-f" else "Q_F-I_F-f",
                 OTHER = if (base) "Q_O-o" else if (tax) "Q_O-I_O-(o+G)" else "Q_O-I_O-o")
  for (key in names(labels)) {
    widget <- sub(paste0("@@", key, "@@"), labels[[key]], widget, fixed = TRUE)
  }
  cat("\n```{=html}", sub("@@TRIALS@@", data, widget, fixed = TRUE), "```\n", sep = "\n")
}

show_base_equilibrium <- function() show_equilibrium("base")

# Display the solved SAM in the same account order at each stage. The first
# two rows and columns are industries. Keep their diagonal zeros visible.
show_teaching_sam <- function(payments, digits = 3, compare = FALSE) {
  # Keep the government account in the same position on both sides of the
  # comparison. The no-tax economy has no government receipts or purchases.
  if (compare && !("Government" %in% rownames(payments))) {
    payments <- rbind(cbind(payments, Government = 0), Government = 0)
  }
  totals <- sam_totals(payments)
  cells <- matrix(sprintf("%.*f", digits, totals), nrow(totals), dimnames = dimnames(totals))
  cells[is.na(totals) | totals == 0] <- ""
  cells[1, 1] <- cells[2, 2] <- "0"
  for (i in 1:2) {
    j <- 3 - i
    cells[i, j] <- paste0('<span class="input-payment"><strong>', cells[i, j], '</strong></span>')
  }
  if (nrow(payments) > 5) {
    # Follow the new account, whichever factor is paying the tax.
    k <- nrow(payments)
    transfers <- which(payments != 0 & (row(payments) == k | col(payments) == k), arr.ind = TRUE)
    for (index in seq_len(nrow(transfers))) {
      pos <- transfers[index, ]
      i <- pos[1]
      j <- pos[2]
      cells[i, j] <- paste0('<span class="new-payment"><strong>', cells[i, j], '</strong></span>')
    }
  }
  corner <- "Recipient ↓<br>Payer →"
  if (compare) {
    if (totals["Government", "Total"] == 0) {
      cells["Government", "Total"] <- cells["Total", "Government"] <- "0"
    }
    # Match the compact account labels in the reader, p. 20.
    labels <- rownames(cells)
    labels[labels == "Household"] <- "HH"
    labels[labels == "Government"] <- "Gov."
    dimnames(cells) <- list(labels, labels)
    corner <- "Account"
  }
  knitr::kable(cbind(rownames(cells), cells), row.names = FALSE, format = "html",
               col.names = c(corner, colnames(cells)),
               align = c("l", rep("r", ncol(cells))), escape = FALSE)
}

# Two-sector diagrams. Source CGE-base.R for the benchmark and taste shock.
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
    firms <- firm_outcomes_at_price(p, 33)
    c(firms$fish[["wage"]], firms$other[["wage"]])
  }, numeric(2))
  p <- wage_equalizing_fish_price(33)
  w <- firm_outcomes_at_price(p, 33)$fish[["wage"]]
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

draw_tax_budget <- function() {
  price <- with_inputs[["fish_price"]]
  income <- with_inputs[["income"]]
  tax <- trial_rate * old_payroll
  cooking_axes(c(30.6, 34.7), c(63.7, 68.7), "Fish", "Other")
  abline(a = income, b = -price, col = "#176b87", lwd = 2.7)
  abline(a = income - tax, b = -price, col = "#a04d26", lty = 2, lwd = 2.7)
  before <- with_inputs[c("fish_home", "other_home")]
  taxed <- trial_basket
  arrows(before[1], before[2], taxed[1], taxed[2], length = .09, lwd = 1.6)
  points(c(before[1], taxed[1]), c(before[2], taxed[2]), pch = 19)
  text(before[1], before[2] + .65, "Budget line before tax", adj = 0, col = "#176b87")
  text(taxed[1], taxed[2] - .65, "Budget line with tax", adj = 1, col = "#a04d26")
}

# Section 2b. Hold the solved price and tax rate fixed to isolate labor choice.
# More fishing workers means fewer workers in Other, so its wage offer rises.
draw_fishing_wages <- function() {
  s <- with_fish_wage_tax
  labor <- seq(26, 37, length.out = 200)
  offers <- vapply(labor, function(L) {
    firms <- firm_outcomes_at_price(s[["fish_price"]], L)
    c(firms$fish[["wage"]], firms$other[["wage"]])
  }, numeric(2))
  take_home <- (1 - s[["fish_wage_rate"]]) * offers[1, ]
  root <- s[["fish_labor"]]
  gross <- s[["fish_wage"]]
  net <- s[["other_wage"]]
  micro_axes(range(labor), c(.39, .69), "Workers in fishing", "Wage per worker",
             c(26, 28, round(root, 2), 34, 37), c(.40, round(net, 3), round(gross, 3), .66))
  segments(root, .39, root, net, col = "#778895", lty = 3)
  segments(26, c(net, gross), root, c(net, gross), col = "#778895", lty = 3)
  lines(labor, offers[1, ], lwd = 2.6, col = "#176b87")
  lines(labor, take_home, lwd = 2.8, lty = 2, col = "#a04d26")
  lines(labor, offers[2, ], lwd = 2.6, col = "#384b5b")
  segments(root, net, root, gross, col = "#a04d26", lwd = 4)
  points(c(root, root), c(gross, net), pch = 19, col = c("#176b87", "#384b5b"))
  text(27.8, .652, "Fishing, gross", col = "#176b87", font = 2, cex = .92)
  text(35.5, .562, "Other", col = "#384b5b", font = 2, cex = .92)
  text(34.3, .407, "Fishing, after tax", col = "#a04d26", font = 2, cex = .92)
  text(root - .18, (net + gross)/2, "Tax", adj = 1, col = "#a04d26", font = 2)
}

# Household budget lines. Hold case B income and the producer price fixed throughout.
# Reveal the budget, the original choice, the tax, then the new choice.
draw_fish_consumption <- function(stage = "after") {
  stage <- match.arg(stage, c("budget", "before", "tax", "after"))
  s <- with_consumption_tax
  income <- s[["income"]]
  producer <- s[["fish_price"]]
  buyer <- s[["consumer_price"]]
  before <- purchases(alpha_after, income, producer)
  after <- purchases(alpha_after, income, buyer)
  taxed <- stage %in% c("tax", "after")
  max_fish <- income / producer
  max_taxed <- income / buyer
  blue <- "#176b87"
  rust <- "#a04d26"
  purple <- "#673f82"
  micro_axes(c(0, 104), c(0, 109), "Fish", "Other",
             seq(0, 100, 20), c(seq(0, 80, 20), round(income, 2)))

  # With no fish the household pays no tax. The vertical intercept stays put.
  polygon(c(0, 0, max_fish), c(0, income, 0), col = "#d8eff2", border = NA)
  if (taxed) {
    polygon(c(0, max_taxed, max_fish), c(income, 0, 0), col = "#ffc178", border = NA)
    segments(0, income, max_taxed, 0, col = rust, lwd = 2.7)
    text(89, 28, "No longer\naffordable", col = "#84390f", font = 2, cex = .89)
    arrows(83, 24, 74, income - 74 * (producer + buyer) / 2,
           length = .08, col = "#84390f", lwd = 1.5)
  }
  segments(0, income, max_fish, 0, col = blue, lty = 2, lwd = 2.7)
  points(0, income, pch = 19, xpd = NA, col = "#263e4b")
  text(16, 29, "Affordable\nbundles", col = "#125566", font = 2, cex = .93)
  labels <- if (taxed) c("Budget before tax", "Budget with tax") else "Budget before tax"
  legend("topright", labels, lty = c(2, 1), col = c(blue, rust),
         lwd = 2.7, cex = .9, bty = "n")
  if (stage == "budget") return(invisible(NULL))

  # Trace the indifference curve through the chosen bundle at unchanged tastes.
  fish <- seq(1, 104, length.out = 800)
  curve_through <- function(bundle) {
    bundle[["other"]] * (bundle[["fish"]] / fish)^(alpha_after / (1 - alpha_after))
  }
  bundle <- if (stage == "after") after else before
  if (stage == "after") {
    lines(fish, curve_through(before), col = "#9984af", lty = 3, lwd = 2)
  }
  lines(fish, curve_through(bundle), col = purple, lwd = 2.5)
  text(81, 49, if (stage == "after") "Indifference curves" else "Indifference curve",
       col = purple, cex = .9)
  f <- bundle[["fish"]]
  o <- bundle[["other"]]
  lines(c(0, f, f), c(o, o, 0), col = "#546e7a", lty = 3, lwd = 1.5)
  text(before[1] + 1, before[2] + 6, sprintf("%.2f fish", before[1]),
       adj = 0, font = 2, col = blue)
  if (stage == "after") {
    points(before[1], before[2], pch = 21, bg = "white", col = blue, lwd = 1.6)
    text(f - 1.5, o - 6, sprintf("%.2f fish", f), adj = 1, font = 2, col = "#152f3b")
  }
  points(f, o, pch = 21, bg = "#152f3b", col = "white", cex = 1.45, lwd = 1.5)
}

# Slide 69. Hold consumer prices at A and find the cheapest way to reach U_B.
# The actual budget increase is about 0.026% of A's income. Enlarge the
# spacing for the sketch only. Both intercept labels use the solved budgets.
draw_tax_ev <- function(stage = "equivalent") {
  stage <- match.arg(stage, c("start", "target", "equivalent"))
  p <- tax_outcomes["consumer_price", "fishing_wages"]
  A <- purchases(alpha_after, budget_A, p)
  H <- purchases(alpha_after, equivalent_income, p)
  stopifnot(abs(H[["fish"]]^alpha_after * H[["other"]]^(1 - alpha_after) -
                  utility[["household_fish"]]) < 1e-8)

  # At the same prices, scaling both goods preserves the tangency.
  scale_H <- (budget_A + sign(ev) * .22 * budget_A) / equivalent_income
  H_plot <- H * scale_H
  intercept <- equivalent_income * scale_H
  xmax <- budget_A / p
  ymax <- budget_A
  blue <- "#176b87"
  rust <- "#a04d26"
  ink <- "#182c3a"
  par(mar = c(0, 0, 0, 0), family = "sans", xaxs = "i", yaxs = "i", cex = 1.23)
  plot.new()
  plot.window(xlim = c(-.355, 1.39) * xmax, ylim = c(-.15, 1.46) * ymax)
  segments(0, 0, 1.34 * xmax, 0, col = ink, lwd = 1.7)
  segments(0, 0, 0, 1.34 * ymax, col = ink, lwd = 1.7)
  text(0, 1.41 * ymax, "Other", col = ink, font = 2)
  text(.67 * xmax, -.09 * ymax, "Fish", col = ink, font = 2)

  # With Other priced at one, each vertical intercept measures expenditure.
  budget_line <- function(height, amount, color) {
    segments(0, height, height / p, 0, lwd = 2.6, lty = 2, col = color)
    points(0, height, pch = 16, cex = .85, col = color)
    text(-.12 * xmax, height, sprintf("%.4f", amount), adj = 1, col = color, font = 2)
  }
  indifference <- function(bundle, label, color) {
    fish <- seq(.04, 1.24, length.out = 800) * xmax
    other <- bundle[["other"]] * (bundle[["fish"]] / fish)^(alpha_after / (1 - alpha_after))
    keep <- other < 1.31 * ymax
    lines(fish[keep], other[keep], col = color, lwd = 3)
    text(1.31 * xmax, tail(other, 1), label, col = color, cex = 1.18)
  }
  budget_line(budget_A, budget_A, blue)
  indifference(A, expression(italic(U)[A]), blue)
  points(A[1], A[2], pch = 21, bg = blue, col = "white", lwd = 1.5, cex = 1.5)
  text(A[1] - .025 * xmax, A[2] - .094 * ymax, "A", col = blue, font = 2, cex = 1.12)
  if (stage == "equivalent") budget_line(intercept, equivalent_income, rust)
  if (stage != "start") indifference(H_plot, expression(italic(U)[B]), rust)
  if (stage == "equivalent") {
    points(H_plot[1], H_plot[2], pch = 21, bg = rust, col = "white", lwd = 1.5, cex = 1.5)
    text(H_plot[1] + .025 * xmax, H_plot[2] + .098 * ymax, "H", col = rust, font = 2, cex = 1.12)
    segments(-.085 * xmax, c(budget_A, intercept), 0, c(budget_A, intercept),
             col = ink, lty = 3)
    arrows(-.064 * xmax, budget_A, -.064 * xmax, intercept, length = .075,
           angle = 25, code = 3, col = ink, lwd = 2)
    text(-.203 * xmax, (budget_A + intercept) / 2, "EV", font = 2, col = ink)
  }
  legend("topright", c("Indifference curves", "Budget lines"), lty = c(1, 2),
         lwd = c(3, 2.6), col = ink, text.col = ink, bty = "n", cex = .95)
}

draw_extension_roots <- function() {
  labor <- seq(29.5, 34, length.out = 180)
  inputs <- vapply(labor, fish_gap_with_inputs, numeric(1))
  wage_tax <- vapply(labor, fish_gap_wage_tax, numeric(1))
  consumption <- vapply(labor, consumption_gap, numeric(1))
  colors <- c("#455661", "#a04d26", "#176b87")
  cooking_axes(range(labor), c(-6.4, 6.7), "Workers in fishing", "Fish supply minus all purchases")
  abline(h = 0, col = "#8b969c")
  lines(labor, inputs, lwd = 2.7, lty = 3, col = colors[1])
  lines(labor, wage_tax, lwd = 2.7, col = colors[2])
  lines(labor, consumption, lwd = 2.7, lty = 2, col = colors[3])
  roots <- c(input_labor, fish_wage_root, consumption_root)
  points(roots, rep(0, 3), pch = 19, col = colors, cex = 1.1)
  legend("topleft", sprintf("%s   %.2f", c("Inputs only", "A. Fishing wages", "B. Fish purchases"), roots),
         lty = c(3, 1, 2), col = colors, lwd = 2.7, bty = "n", cex = .88)
}
