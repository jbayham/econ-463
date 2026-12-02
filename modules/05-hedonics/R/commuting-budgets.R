# Coordinates are schematic. Holding q*c constant gives the same utility at A and B.
draw_commuting_budget <- function(stage) {
  stopifnot(stage %in% c("near", "same rent", "equilibrium"))
  par(mar = c(2.0, 3.1, 0.55, 0.8), family = "sans", xaxs = "i", yaxs = "i")
  plot.new()
  plot.window(xlim = c(-0.04, 6.85), ylim = c(-0.15, 5.9))
  arrows(0, 0, 6.55, 0, length = 0.07)
  arrows(0, 0, 0, 5.6, length = 0.07)
  text(6.65, -0.07, expression(q), xpd = NA)
  text(-0.04, 5.78, expression(c), xpd = NA)
  near <- "#176b87"
  far <- "#944612"
  segments(0, 5, 3.6, 0, col = near, lwd = 2)
  text(0, 5, expression(y-t*x[0]), pos = 2, xpd = NA)
  if (stage != "near") {
    segments(0, 3, 2.16, 0, lty = "dashed", col = "gray40", lwd = 1.8)
    text(0, 3, expression(y-t*x[1]), pos = 2, xpd = NA)
  }
  if (stage == "equilibrium") {
    segments(0, 3, 6, 0, col = far, lwd = 2.3)
    segments(3, 0, 3, 1.5, lty = "dotted")
    text(3, 0, expression(q[1]), pos = 1, xpd = NA)
  }
  q <- seq(0.83, 6.15, length.out = 160)
  lines(q, 4.5 / q, lwd = 2)
  text(6.15, 4.5 / 6.15, expression(bar(u)), pos = 4)
  segments(1.8, 0, 1.8, 2.5, lty = "dotted")
  text(1.8, 0, expression(q[0]), pos = 1, xpd = NA)
  points(1.8, 2.5, pch = 16)
  text(1.8, 2.5, "A", pos = 3, offset = 0.45)
  if (stage == "equilibrium") {
    points(3, 1.5, pch = 21, bg = "white")
    text(3, 1.5, "B", pos = 3, offset = 0.45)
  }
}
