# Rebuild the teaching SAM from the course root. Units: trillion 2023 VND.
# IFPRI (2025), Vietnam Nexus SAM v1, doi:10.7910/DVN/9EHOYK and data paper
# hdl.handle.net/10568/176250. The distributed teaching CSV suffices for the lab.
src <- "references/vietnam-regional-sam/national/IFPRI_SAM_VNM_2023_SAM.csv"
raw <- read.csv(src, check.names = FALSE, colClasses = "character",
                fileEncoding = "UTF-8-BOM", na.strings = "")
amount <- function(v) as.numeric(gsub(",", "", ifelse(is.na(v), "0", v)))
s <- vapply(raw[-(1:2)], amount, numeric(nrow(raw)))
rownames(s) <- raw$Code
stopifnot(identical(rownames(s), colnames(s)))
act <- raw$Code[startsWith(raw[[1]], "Activities - ")]
com <- raw$Code[startsWith(raw[[1]], "Commodities - ")]
hh <- grep("^hhd-", raw$Code, value = TRUE)
lab <- grep("^flab-", raw$Code, value = TRUE)
groups <- list(ag = c("maiz","rice","ocer","puls","oils","root","vege","sugr",
                      "toba","cott","frui","coff","ocrp","catt","poul","oliv","fore","fish"),
               mine_util = c("mine","elec","watr"), food = c("food","beve"),
               other_mfg = c("text","wood","chem","nmet","metl","mach","oman"),
               construction = "cons", trade_transport = c("trad","tran"),
               services = c("hotl","comm","fsrv","real","bsrv","padm","educ","heal","osrv"))
group_matrix <- function(codes) {
  m <- t(vapply(groups, function(g) substring(codes, 2) %in% g, logical(length(codes))))
  stopifnot(all(colSums(m) == 1))
  m
}
activity <- group_matrix(act)
good <- group_matrix(com)
sectors <- names(groups)
imports <- paste0("m_", sectors)
output <- drop(activity %*% s["total", act])

# Allocate each detailed commodity's purchases to producers and imports,
# including imported content of margin services. Home production bypasses markets.
supply <- s["total", com]
domestic <- activity %*% sweep(s[act, com], 2, supply, "/")
foreign <- sweep(good, 2, s["row", com] / supply, "*")
origin <- rbind(domestic, foreign)
rownames(origin) <- c(sectors, imports)
margin_basket <- s[com, "trc"] / s["total", "trc"]
margin_share <- s["trc", com] / supply
stopifnot(all(margin_share[margin_basket > 0] == 0))
origin <- origin + drop(origin %*% margin_basket) %o% margin_share

# Separate fixed capital formation (including stocks) from household utility.
buyers <- cbind(s[com, act] %*% t(activity), household = rowSums(s[com, hh]),
                government = s[com, "gov"], formation = s[com, "s-i"] + s[com, "dstk"],
                abroad = s[com, "row"])
use <- origin %*% buyers
use[sectors, "household"] <- use[sectors, "household"] + drop(activity %*% rowSums(s[act, hh]))
supply_total <- setNames(c(output, good %*% s["row", com]), rownames(use))
# Preserve every industry input cell. Reconcile the release's small accounting
# discrepancies once, in the largest final use of each origin/sector.
final <- c("household", "government", "formation", "abroad")
adjustment <- supply_total - rowSums(use)
for (i in seq_len(nrow(use))) {
  j <- final[which.max(use[i, final])]
  use[i, j] <- use[i, j] + adjustment[i]
}

accounts <- c(rownames(use), "labor", "capital_land", final)
sam <- matrix(0, length(accounts), length(accounts), dimnames = list(accounts, accounts))
sam[rownames(use), colnames(use)] <- use
sam["labor", sectors] <- drop(activity %*% colSums(s[lab, act]))
sam["capital_land", sectors] <- drop(activity %*% colSums(s[c("fcap","flnd"), act]))
sam["household", c("labor", "capital_land")] <- rowSums(sam[c("labor", "capital_land"), ])
sam["abroad", imports] <- supply_total[imports]
# Basic-price accounts: retain intermediate tax wedges per unit of output;
# net other domestic taxes/transfers into one household tax. Keep the fixed
# wedge on existing foreign deliveries so gross export receipts match IFPRI.
sam["government", sectors] <- output - colSums(sam[, sectors])
export_receipts <- sum(s[com, "row"])
sam["government", "abroad"] <- export_receipts - sum(use[, "abroad"])
sam["formation", "government"] <- sum(use[, "formation"])
sam["government", "household"] <- sum(sam[, "government"]) - sum(sam["government", ])
transfer <- sum(s["row", com]) - export_receipts
if (transfer < 0) sam["abroad", "household"] <- -transfer else sam["household", "abroad"] <- transfer

# Check the all-origins purchases and output against Module 6 before using
# Module 7's separate producer and import accounts.
m6 <- "modules/06-input-output/data"
previous <- as.matrix(read.csv(file.path(m6, "vietnam-2023-inputs.csv"), row.names = "supplier"))
sector_accounts <- read.csv(file.path(m6, "vietnam-2023-accounts.csv"))
stopifnot(identical(rownames(previous), sectors), identical(colnames(previous), sectors),
          max(abs(previous - good %*% buyers[, sectors])) < 1e-9,
          identical(sectors, sector_accounts$sector), max(abs(output - sector_accounts$output)) < 1e-9,
          max(abs(adjustment)) < 0.05, min(sam) >= 0,
          max(abs(rowSums(sam) - colSums(sam))) < 1e-9)
write.csv(sam, "modules/07-cge/data/vietnam-2023-teaching-sam.csv")
cat("Largest final-use reconciliation (trillion VND):", max(abs(adjustment)), "\n")
print(round(adjustment, 6))
