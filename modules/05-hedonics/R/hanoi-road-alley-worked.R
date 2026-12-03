# ECON 463 | Hanoi housing listings: what is a main-road address worth?
# Student starter. Complete each TODO before moving on.
# In RStudio, run one block at a time with Ctrl+Enter (Cmd+Enter on a Mac).
# You will describe the listings, explore an interactive plot, fit four models,
# and make an editable Word table. Allow 120 minutes, including a break.

# 1. Import and inspect the listings | 0–10 min ----
# Once per computer, if needed, run this in the Console:
# install.packages(c("dplyr", "plotly", "readr", "modelsummary", "flextable"))
library(dplyr)

# The class CSV is a subset of Manh Nguyen's 2025 Vietnamese listings
# (CC BY 4.0): https://doi.org/10.5281/zenodo.17115745
# One row is one advertisement for a private house in Hanoi. The course
# extract keeps listings whose advertised and recorded price units agree.
csv_file <- "https://jbayham.github.io/econ-463/problem%20sets/data/hanoi-road-alley.csv"
# If working offline with the downloaded CSV, uncomment the next line:
# csv_file <- file.choose()
listings <- read.csv(csv_file, na.strings = c("", "NA"))
glimpse(listings)
head(listings)

# Price is the total asking price in MILLIONS of VND; 
# Area is listed m².
# main_road is 1 for a main-road house and 0 for an alley house. 
# A neighborhood code identifies a ward–district pair with listings in both positions.
# An empty code became NA at import. What would we lose by dropping it now?
# summarise() operates on a row and returns one row per group.
summarise(listings, rows = n(), missing_neighborhood = sum(is.na(neighborhood)))


# 2. Make variables we can read 
# Read %>% as "then"; the output is past into the next function as the first argument 
# mutate() adds columns while keeping the rows. 
# if_else() labels the two road positions.
# Keep the original Price and the numeric main_road for the regressions.
homes <- listings %>%
  mutate(.data = .,
         position = if_else(main_road == 1, "Main road", "Alley"),
         price_m2 = Price/Area,
         # TODO: insert price_m2 = ... here, followed by a comma.
         # Use the original columns to get millions of VND per m².
         price_bn = Price / 1000)

# TODO: Add price_m2 to select() 
homes %>% select(Price, Area, position, price_m2, price_bn) %>% head()


# 3. Build a two-row summary table 
# group_by() splits the listings; 
# n() counts listings. 
market_summary <- homes %>%
  group_by(position) %>%
  summarise(listings = n(),
            median_price_bn = median(price_bn),
            median_price_m2 = median(price_m2),
            # TODO: insert median_price_bn and median_price_m2 here. Use
            # median() on each price column and put a comma after each line.
            median_area_m2 = median(Area))

print(market_summary)
# Compare the group medians. In which group is a typical house larger?
# More expensive? What does that suggest about comparing prices alone?

# 4. Explore the price–area relationship 
# One point per listing. The ~ tells Plotly to look up a column in homes.
# Equal steps along a log axis represent equal ratios (e.g., 20 to 40 m²
# takes the same distance as 40 to 80 m²). Hover values use original units.
library(plotly)

price_plot <- plot_ly(homes, x = ~Area, y = ~price_bn,
  color = ~position,
  # TODO: add color = ~position, then rerun the whole chart block.
  colors = c("#147D80", "#BD561E"),
  type = "scatter", mode = "markers", marker = list(size = 5, opacity = 0.45),
  hovertemplate = "%{x} m²<br>%{y} billion VND<extra>%{fullData.name}</extra>"
) %>%
  plotly::layout(xaxis = list(title = "Listed area (m²)", type = "log"),
                 yaxis = list(title = "Total asking price (billion VND)", type = "log"))

print(price_plot)

# In the Viewer, drag to zoom around 40–80 m². 
# Hover to read prices, 
# click legend entries to hide/show a group, 
# click home button to reset
# Around 50 m², do the two price ranges overlap? 
# Which comparison would you want a regression to make? 

#Export data to create map in kepler.gl
library(readr)
write_csv(listings,"hanoi_listings.csv", na = "")
getwd()
# Break 

# 5. Estimate the road premium 
# In lm(outcome ~ predictors, data = ...), ~ separates the dependent from independent variables. data is the table with the variables
# Use log() to transform price. 
# Switching main_road from 0 to 1 compares a main-road listing with an alley listing. 
# Before running, predict the sign.
road_all <- lm(log(price_bn) ~ main_road, data = homes)
coef(road_all)
summary(road_all)

# Recall functions from last class. Give this one a fitted model; it returns
# the road premium in percent. [["main_road"]] selects the named coefficient.
# A slope b in log price gives a price ratio exp(b). Subtract 1 for the
# proportional difference and multiply by 100 for a percentage.
road_pct <- function(fit) {
  b <- coef(fit)[["main_road"]]
  100 * (exp(b) - 1)
}

road_pct(road_all)


# TODO: add log listed area as the second predictor. Start with this line:
road_area <- lm(log(price_bn) ~ main_road + log(Area), data = homes)

road_pct(road_area)

# Uncomment it and the checks below after filling the blank.
nobs(road_all)
nobs(road_area)
# road_pct(area_all)


# Write one sentence comparing the two premiums and give the sample size.

# 6. Compare homes within neighborhoods 
# First change only the sample. 
# Next change only the controls. 
# If we did both in one step, we couldn't tell which change moved the road premium.
# filter() keeps the rows where a condition is TRUE. is.na() tests for a
# missing value and ! means "not". 
# Complete and run each commented block.

# TODO: keep rows with a recorded neighborhood code.
coded <- homes %>% filter(!is.na(neighborhood))
nrow(coded)

n_distinct(coded$neighborhood)

#
# Check whether the codes really contain both road positions:
coded %>%
  group_by(neighborhood) %>%
  summarise(positions = n_distinct(main_road)) %>%
  count(positions, name = "neighborhoods")


coded %>%
  group_by(neighborhood,position) %>%
  summarize(count=n())

# TODO: refit the area_all formula on coded. 
area_coded <- lm(log(price_bn) ~ main_road + log(Area),data = coded) 

# Then add factor(neighborhood) on the SAME rows. 
within_coded <- lm(log(price_bn) ~ main_road + log(Area) + factor(neighborhood),data = coded) 

# A factor gives each neighborhood its own baseline price level.
road_pct(area_coded)
road_pct(within_coded)

# Compare area_all with area_coded. Then compare area_coded with within_coded.

# An alley house has a fitted asking price of 10 billion VND. 
# Use the unrounded modeled premium. What is the extra asking price? The new total?
# alley_bn <- 10
# extra_bn <- ____                 # baseline times the proportional difference
# alley_bn + extra_bn

# 7. Make a results table you can copy 
# Column labels show which listings and controls enter each model.
models <- list("All, raw" = road_all)

# TODO: add the three fitted models to the named list. For example:
# models[["All + area"]] <- area_all
# models[["Coded + area"]] <- ____
# models[["Coded + FE"]] <- ____

# Run this supplied loop as a block. It puts the percentage you calculated
# beside each model so you can read it directly from the table.
premium_row <- data.frame(term = "Road premium (%)")
for (label in names(models)) {
  premium_row[[label]] <- sprintf("%.1f", road_pct(models[[label]]))
}

library(modelsummary)
results_table <- modelsummary(
  models, 
  output = "flextable",
  title = "Road access and asking prices in Hanoi",
  coef_map = c("main_road" = "Main road (alley = 0)", "log(Area)" = "Log listed area"),
  gof_map = data.frame(raw = "nobs", clean = "Listings", fmt = 0),
  add_rows = premium_row, statistic = NULL, stars = FALSE, fmt = 3,
  notes = "Outcome is log total asking price in millions of VND. FE denotes neighborhood fixed effects."
)

# Give the row labels extra space in the Word table. Widths are in inches.
results_table <- results_table %>%
  flextable::width(width = 1.05) %>%
  flextable::width(j = 1, width = 1.9)

print(results_table)
# After all FOUR columns appear, uncomment and run the export. In Word,
# select the table with its top-left handle to copy it into your document.
# flextable::save_as_docx(results_table, path = "hanoi-road-alley-models.docx")

getwd()  # The file will be in this folder.

# Exit question: What does the final premium tell a seller? Could it tell
# the city how much a house would sell for after widening its alley? Why?

# How would you prompt AI to do this analysis?
