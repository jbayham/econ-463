# ECON 463, Module 5. All three samples are invented for classroom practice.
# Run this file from any directory in base R.

rentals <- data.frame(
  km = 1:5,
  rent = c(880, 840, 845, 800, 785)  # Currency units (CU) per month
)
rent_fit <- lm(rent ~ km, data = rentals)
print(coef(rent_fit))
plot(rent ~ km, data = rentals, pch = 19,
     xlab = "Distance to work (km)", ylab = "Monthly rent (CU)")
abline(rent_fit, col = "#176b87", lwd = 2)

sales <- data.frame(
  db = c(55, 55, 60, 60, 65, 65, 70, 70),
  m2 = c(130, 110, 120, 100, 110, 90, 100, 80),
  price_k = c(300, 274, 286, 252, 260, 234, 246, 212)  # Thousands of CU
)
raw <- lm(price_k ~ db, data = sales)
adjusted <- lm(price_k ~ db + m2, data = sales)
print(coef(raw))
print(coef(adjusted))

# A home at 62 dB relative to one at 65 dB, holding floor area fixed.
change_db <- 62 - 65
print(unname(coef(adjusted)["db"]) * change_db * 1000)

# Asking prices in thousands of CU. park = 1 means the home faces a park.
ads <- data.frame(
  ward = rep(c("East", "West", ""), c(5, 5, 2)),
  park = c(0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 1),
  area = c(70, 85, 80, 95, 105, 65, 80, 95, 90, 105, 75, 95),
  ask = c(150, 172, 198, 224, 250, 118, 142, 170, 184, 209, 155, 215)
)
pooled <- lm(log(ask) ~ park, data = ads)
size <- lm(log(ask) ~ park + log(area), data = ads)
known <- subset(ads, !is.na(ward) & ward != "")
size_known <- lm(log(ask) ~ park + log(area), data = known)
within_ward <- lm(log(ask) ~ park + log(area) + factor(ward), data = known)
for (model in list(pooled, size, size_known, within_ward)) {
  print(100 * expm1(coef(model)["park"]))
}
print(150000 * expm1(coef(within_ward)["park"]))
