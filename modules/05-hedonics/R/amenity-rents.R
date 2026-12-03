# Module 5 | How do Hanoi apartment rents vary with advertised amenities?
# Run the script in RStudio. Both listing datasets load from the course website.
# One-time setup, if needed: install.packages(c("dplyr", "readr", "jsonlite", "fixest"))
library(dplyr)
library(readr)

data_url <- "https://jbayham.github.io/econ-463/modules/05-hedonics/data"
input <- function(name) read_csv(paste(data_url, name, sep = "/"),
  col_types = cols(.default = col_character()), show_col_types = FALSE)
details <- input("hanoi-detail-pages-amenities-wide.csv")
prices <- input("hanoi-property-listings-expanded-2026-12-02.csv") |>
  select(listing_url, listing_id, listing_type, property_type, asking_price_vnd_approx,
         price_period, floor_area_m2, bedrooms, bathrooms, agency)
ads <- inner_join(details, prices, by = c("listing_url", "listing_id", "listing_type",
                                          "property_type"), relationship = "one-to-one")
stopifnot(nrow(ads) == nrow(details), !anyDuplicated(ads$listing_url))

apartments <- filter(ads, listing_type == "rent", price_period == "month", property_type == "apartment")
amenities <- c("unit_balcony", "unit_air_conditioning", "outdoor_childrens_playground", "outdoor_swimming_pool")
furnishing <- c("unit_fully_furnished", "unit_furnished_unspecified", "unit_partly_furnished", "unit_unfurnished")
detail_area <- function(s) {
  label <- jsonlite::fromJSON(s)[["Living space"]]
  if (is.null(label)) return(NA_real_)
  compact <- gsub("[[:space:]\u00a0]", "", label)
  stopifnot(grepl("^[0-9]+([.][0-9]+)?m²$", compact))
  as.numeric(sub("m²$", "", compact))
}
apartments <- apartments |>
  mutate(area = vapply(other_parameters_json, detail_area, numeric(1)),
         rent = as.numeric(asking_price_vnd_approx), beds = as.numeric(bedrooms),
         baths = as.numeric(bathrooms), across(all_of(c(amenities, furnishing)), as.numeric))

# The ad itself quotes an unambiguous monthly VND rent; keep this correction
# local to the analysis and also fit the model without the disputed record.
conflict <- apartments$listing_id == "3042"
if (any(conflict)) {
  stopifnot(all(grepl("10.5 million VND/month", apartments$property_description[conflict], fixed = TRUE)))
  apartments$rent[conflict] <- 10500000
}
eligible <- apartments |>
  filter(between(area, 15, 500), rent > 0, !is.na(district), !is.na(agency),
         if_all(all_of(c(amenities, furnishing)), ~ !is.na(.x))) |>
  mutate(bed_group = factor(coalesce(as.character(pmin(beds, 4)), "Unreported")),
         bath_group = factor(coalesce(as.character(pmin(baths, 3)), "Unreported")),
         pin = if_else(is.na(latitude_on_detail_page) | is.na(longitude_on_detail_page),
                       NA_character_, paste(as.numeric(latitude_on_detail_page),
                                            as.numeric(longitude_on_detail_page), sep = ",")))
sample <- eligible |> filter(!is.na(beds), !is.na(baths)) |> droplevels()
repeated_pins <- sample |> filter(!is.na(pin)) |> group_by(pin) |> filter(n() >= 2) |> ungroup()

base_terms <- paste(c(amenities, "splines::ns(log(area), df = 3)", "bed_group", "bath_group",
                      furnishing), collapse = " + ")
district_spec <- as.formula(paste("log(rent) ~", base_terms, "| district + agency"))
pin_spec <- as.formula(paste("log(rent) ~", base_terms, "| pin + agency"))
fit_district <- function(data) fixest::feols(district_spec, data = data, vcov = ~district, fixef.rm = "none")
models <- list(
  district_agency = fit_district(sample),
  district_agency_on_repeated_pins = fit_district(repeated_pins),
  same_map_pin_agency = fixest::feols(pin_spec, data = repeated_pins, vcov = ~pin, fixef.rm = "none"),
  retain_unreported_room_counts = fit_district(eligible),
  exclude_disputed_rent = fit_district(filter(sample, listing_id != "3042"))
)
# Sensitivity to repeat ads: only collapse listings with identical text, rent,
# area and room counts; an ad without a description retains its own identity.
dedup <- sample |>
  mutate(text_key = if_else(is.na(property_description), listing_url,
                            tolower(gsub("[[:space:]]+", " ", trimws(property_description))))) |>
  distinct(district, text_key, rent, area, beds, baths, .keep_all = TRUE)
models$collapse_duplicate_ads <- fit_district(dedup)

extract <- function(fit, name) {
  bounds <- confint(fit)[amenities, , drop = FALSE]
  data.frame(model = name, listings = nobs(fit), amenity = amenities,
             pct = 100 * expm1(coef(fit)[amenities]),
             low_95 = 100 * expm1(bounds[, 1]), high_95 = 100 * expm1(bounds[, 2]),
             r_squared = as.numeric(fixest::r2(fit, "r2")), row.names = NULL)
}
results <- bind_rows(Map(extract, models, names(models)))
write_csv(results, "hanoi-apartment-amenity-rent-estimates.csv")
message("Saved estimates to ", file.path(getwd(), "hanoi-apartment-amenity-rent-estimates.csv"))
print(as.data.frame(results), digits = 3, row.names = FALSE)
cat("\nMatched ads:", nrow(ads), "Monthly apartments:", nrow(apartments),
    "Model districts:", n_distinct(sample$district), "Agencies:", n_distinct(sample$agency),
    "Median model rent:", median(sample$rent), "Repeated pin groups:", n_distinct(repeated_pins$pin), "\n")
print(sample |> group_by(agency) |> summarise(n = n(), across(all_of(amenities), mean)))
print(repeated_pins |> group_by(pin) |> summarise(across(all_of(amenities), ~ n_distinct(.x) > 1)) |>
        summarise(across(all_of(amenities), sum)))
print(sample |> summarise(across(all_of(amenities), sum)))
cat("Balcony omitted from unit tags but mentioned in description:",
    sum(sample$unit_balcony == 0 & grepl("\\bbalcon(y|ies)\\b", sample$property_description, ignore.case = TRUE)),
    "of", sum(sample$unit_balcony == 0), "listings omitting the balcony tag.\n")
