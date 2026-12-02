# =====================================================================
# Religion in Ukraine, 2036 — believing, belonging, practice
# Data: WVS Trend File 1981-2022 (v4.1), the WVS half of the joint
#       EVS/WVS (Integrated Values Surveys) file. Country: Ukraine.
# Run:  Rscript analysis.R path/to/Trends_VS_1981_2022_Rds_v4_1.rds
# Needs only base R (stats, graphics). Outputs go to results/.
# =====================================================================

set.seed(2036)
args  <- commandArgs(trailingOnly = TRUE)
PATH  <- if (length(args)) args[1] else "data/Trends_VS_1981_2022_Rds_v4_1.rds"
CTRY  <- "UKR"
TARGET <- 2036
B     <- 300          # bootstrap replications
dir.create("results", showWarnings = FALSE)

# ---------------------------------------------------------------------
# 1. Load and recode
# ---------------------------------------------------------------------
raw <- readRDS(PATH)
d <- as.data.frame(raw[raw$COUNTRY_ALPHA == CTRY,
                       c("S020", "S017", "X002", "X003", "F025", "F028", "F050")])
rm(raw); invisible(gc())
names(d) <- c("year", "w", "birth", "age", "denom", "attend", "god")
d <- d[d$birth > 1900 & d$age >= 18, ]          # drop missing birth year
d$w <- d$w / ave(d$w, d$year)                    # weights average 1 per wave

# BELIEVING: F050 "Believe in God" (1 = yes, 0 = no). Not asked in 2006.
d$believing <- ifelse(d$god %in% c(0, 1), d$god, NA)
# BELONGING: F025 religious denomination; 0 = "do not belong to a denomination"
d$belonging <- ifelse(d$denom >= 0, as.integer(d$denom > 0), NA)
# Sensitivity: in 2020 many answers are "don't know"/"no answer" (-1/-2).
# Alternative coding counts those as NOT belonging.
d$belonging_alt <- ifelse(d$denom >= 0, as.integer(d$denom > 0),
                          ifelse(d$denom %in% c(-1, -2), 0L, NA))
# PRACTICE: F028 attendance at religious services, apart from weddings/funerals.
# 1 = more than once a week, 2 = once a week, 3 = once a month ... 8 = never.
# Practising = at least once a month (codes 1-3).
d$practice <- ifelse(d$attend %in% 1:8, as.integer(d$attend <= 3), NA)

d$cohort <- cut(d$birth, c(-Inf, 1929, 1939, 1949, 1959, 1969, 1979, 1989, Inf),
                labels = c("before 1930", "1930s", "1940s", "1950s",
                           "1960s", "1970s", "1980s", "1990 or later"))

DIMS  <- c("believing", "belonging", "practice")
WAVES <- sort(unique(d$year))
wmean <- function(y, w) { ok <- !is.na(y); sum(y[ok] * w[ok]) / sum(w[ok]) }

# ---------------------------------------------------------------------
# 2. Descriptive system: by wave and by birth cohort x wave
# ---------------------------------------------------------------------
by_wave <- do.call(rbind, lapply(c(DIMS, "belonging_alt"), function(v)
  do.call(rbind, lapply(WAVES, function(yr) {
    s <- d[d$year == yr & !is.na(d[[v]]), ]
    if (!nrow(s)) return(NULL)
    p <- wmean(s[[v]], s$w); n <- nrow(s)
    data.frame(dimension = v, year = yr, share = round(100 * p, 1),
               ci_low  = round(100 * (p - 1.96 * sqrt(p * (1 - p) / n)), 1),
               ci_high = round(100 * (p + 1.96 * sqrt(p * (1 - p) / n)), 1), n = n)
  }))))
write.csv(by_wave, "results/table_by_wave.csv", row.names = FALSE)

by_cohort <- do.call(rbind, lapply(DIMS, function(v)
  do.call(rbind, lapply(WAVES, function(yr)
    do.call(rbind, lapply(levels(d$cohort), function(co) {
      s <- d[d$year == yr & d$cohort == co & !is.na(d[[v]]), ]
      if (nrow(s) < 30) return(NULL)               # too few to show
      data.frame(dimension = v, year = yr, cohort = co,
                 share = round(100 * wmean(s[[v]], s$w), 1), n = nrow(s))
    }))))))
write.csv(by_cohort, "results/table_by_cohort_wave.csv", row.names = FALSE)

# ---------------------------------------------------------------------
# 3. Forecast models (logistic regressions, survey weights)
#   A "Cohort replacement": each birth year keeps the level it had in the
#      latest wave; change comes only from old cohorts being replaced by
#      young ones.            y ~ birth year + wave (as categories)
#   B "Cohort + trend": cohort differences AND the period trend between
#      waves both continue.   y ~ birth year + linear time
#   C "Aggregate trend": simple extrapolation of the national trend line,
#      ignoring cohorts.      y ~ linear time
# Population in the target year = age structure of the latest wave,
# with birth year = target year - age (people born up to 2018 are adults
# in 2036; their level is extrapolated from the cohort slope).
# ---------------------------------------------------------------------
fit_predict <- function(s, v, target, popframe) {
  s <- s[!is.na(s[[v]]), ]
  s$y <- s[[v]]; s$bc <- (s$birth - 1960) / 10; s$t <- (s$year - 2000) / 10
  last <- max(s$year)
  nd <- data.frame(bc = (target - popframe$age - 1960) / 10,
                   t = (target - 2000) / 10, year = factor(last, levels = sort(unique(s$year))))
  s$yearf <- factor(s$year); nd$yearf <- nd$year
  q <- function(f) suppressWarnings(glm(f, family = quasibinomial, data = s, weights = w))
  mA <- q(y ~ bc + yearf); mB <- q(y ~ bc + t); mC <- q(y ~ t)
  pw <- popframe$w / sum(popframe$w)
  c(A = sum(pw * predict(mA, nd, type = "response")),
    B = sum(pw * predict(mB, nd, type = "response")),
    C = sum(pw * predict(mC, nd, type = "response")))
}

boot_forecast <- function(s, v, target, popframe) {
  point <- fit_predict(s, v, target, popframe)
  bs <- replicate(B, {
    idx <- unlist(lapply(split(seq_len(nrow(s)), s$year),
                         function(i) sample(i, length(i), replace = TRUE)))
    pidx <- sample(seq_len(nrow(popframe)), replace = TRUE)
    fit_predict(s[idx, ], v, target, popframe[pidx, ])
  })
  data.frame(model = names(point), point = 100 * point,
             low = 100 * apply(bs, 1, quantile, 0.05),
             high = 100 * apply(bs, 1, quantile, 0.95))
}

summarise_range <- function(fc) data.frame(
  central = mean(fc$point[fc$model %in% c("A", "B")]),
  range_low = min(fc$low), range_high = max(fc$high))

# ---------------------------------------------------------------------
# 4. Self-test (back-cast): fit on waves before 2020, "predict" 2020
# ---------------------------------------------------------------------
backcast <- do.call(rbind, lapply(c(DIMS, "belonging_alt"), function(v) {
  train <- d[d$year < 2020, ]
  pop   <- train[train$year == max(train$year[!is.na(train[[v]])]), c("age", "w")]
  fc    <- boot_forecast(train, v, 2020, pop)
  obs   <- by_wave[by_wave$dimension == v & by_wave$year == 2020, ]
  cbind(dimension = v, fc, observed_2020 = obs$share,
        error = round(fc$point - obs$share, 1))
}))
backcast[, c("point", "low", "high")] <- round(backcast[, c("point", "low", "high")], 1)
write.csv(backcast, "results/backcast_2020.csv", row.names = FALSE)

# ---------------------------------------------------------------------
# 5. Forecast to 2036, using all waves
# ---------------------------------------------------------------------
pop2020 <- d[d$year == max(WAVES), c("age", "w")]
fc_all <- lapply(setNames(c(DIMS, "belonging_alt"), c(DIMS, "belonging_alt")),
                 function(v) boot_forecast(d, v, TARGET, pop2020))
forecast <- do.call(rbind, lapply(names(fc_all), function(v)
  cbind(dimension = v, fc_all[[v]])))
forecast[, c("point", "low", "high")] <- round(forecast[, c("point", "low", "high")], 1)
write.csv(forecast, "results/forecast_2036_by_model.csv", row.names = FALSE)

# Back-cast error (mean absolute error of the three models) is added to the
# model range on both sides, so the self-test feeds into the final range.
bc_err <- tapply(abs(backcast$error), backcast$dimension, mean)
summary_tab <- do.call(rbind, lapply(names(fc_all), function(v) {
  r <- summarise_range(fc_all[[v]])
  last <- by_wave[by_wave$dimension == v & by_wave$year == max(WAVES), "share"]
  data.frame(dimension = v, observed_2020 = last,
             forecast_2036_central = round(r$central, 1),
             model_range_low = round(r$range_low, 1), model_range_high = round(r$range_high, 1),
             backcast_error = round(bc_err[[v]], 1),
             range_low  = round(max(0,   r$range_low  - bc_err[[v]]), 1),
             range_high = round(min(100, r$range_high + bc_err[[v]]), 1))
}))
# Belonging: the 2020 wave codes few people as "no denomination" (3%) and
# many as don't know / no answer (21%). We report one combined belonging
# forecast spanning both codings.
bl <- summary_tab[summary_tab$dimension %in% c("belonging", "belonging_alt"), ]
summary_tab <- rbind(summary_tab, data.frame(
  dimension = "belonging_combined", observed_2020 = NA,
  forecast_2036_central = round(mean(bl$forecast_2036_central), 1),
  model_range_low = min(bl$model_range_low), model_range_high = max(bl$model_range_high),
  backcast_error = NA, range_low = min(bl$range_low), range_high = max(bl$range_high)))
write.csv(summary_tab, "results/forecast_2036_summary.csv", row.names = FALSE)

# ---------------------------------------------------------------------
# 6. Charts
# ---------------------------------------------------------------------
cols  <- c(believing = "#2E6DB4", belonging = "#C8553D", practice = "#3A8F5C")
title <- c(believing = "Believing (believes in God)",
           belonging = "Belonging (member of a denomination)",
           practice  = "Practice (attends services monthly+)")

# 6a. Trend + forecast range
png("results/fig1_trend_forecast.png", width = 1500, height = 560, res = 130)
par(mfrow = c(1, 3), mar = c(5, 4, 3, 1))
for (v in DIMS) {
  o <- by_wave[by_wave$dimension == v, ]
  s <- summary_tab[summary_tab$dimension == ifelse(v == "belonging", "belonging_combined", v), ]

  plot(o$year, o$share, type = "b", pch = 19, col = cols[v], lwd = 2,
       xlim = c(1994, 2038), ylim = c(0, 100), xlab = "Year", ylab = "% of adults",
       main = title[v], cex.main = 0.95)
  arrows(o$year, o$ci_low, o$year, o$ci_high, angle = 90, code = 3, length = 0.03, col = cols[v])
  rect(2035, s$range_low, 2037, s$range_high, col = adjustcolor(cols[v], 0.15), border = NA)
  rect(2035, s$model_range_low, 2037, s$model_range_high, col = adjustcolor(cols[v], 0.4), border = NA)
  if (v == "belonging") { a <- by_wave[by_wave$dimension == "belonging_alt", ]
    points(a$year, a$share, pch = 1, col = cols[v]); lines(a$year, a$share, lty = 3, col = cols[v])
    legend("bottomleft", c("main coding", "2020 don't know = none"), pch = c(19, 1),
           lty = c(1, 3), col = cols[v], bty = "n", cex = 0.75) }
  segments(max(o$year), tail(o$share, 1), 2036, s$forecast_2036_central, lty = 2, col = cols[v])
  points(2036, s$forecast_2036_central, pch = 18, cex = 1.8, col = cols[v])
  text(2031, s$forecast_2036_central + 6, sprintf("%.0f%%\n(%.0f-%.0f)", s$forecast_2036_central,
       s$model_range_low, s$model_range_high), cex = 0.8)
  grid(col = "grey90")
  mtext("dark box = model range; light box = widened by back-cast error", 1, 3.5, cex = 0.6)
}
dev.off()

# 6b. Cohort x wave
wcol <- setNames(c("#BBBBBB", "#888888", "#E09F3E", "#540B0E"), WAVES)
png("results/fig2_cohorts.png", width = 1500, height = 560, res = 130)
par(mfrow = c(1, 3), mar = c(7, 4, 3, 1))
for (v in DIMS) {
  plot(NA, xlim = c(1, nlevels(d$cohort)), ylim = c(0, 100), xaxt = "n",
       xlab = "", ylab = "% of cohort", main = title[v], cex.main = 0.95)
  axis(1, at = seq_len(nlevels(d$cohort)), labels = levels(d$cohort), las = 2, cex.axis = 0.8)
  for (yr in WAVES) {
    s <- by_cohort[by_cohort$dimension == v & by_cohort$year == yr, ]
    if (!nrow(s)) next
    lines(match(s$cohort, levels(d$cohort)), s$share, type = "b", pch = 19, col = wcol[as.character(yr)], lwd = 2)
  }
  legend("bottomleft", legend = WAVES[WAVES %in% by_cohort$year[by_cohort$dimension == v]],
         col = wcol[as.character(WAVES[WAVES %in% by_cohort$year[by_cohort$dimension == v]])],
         lwd = 2, pch = 19, bty = "n", cex = 0.8, title = "Survey wave")
  grid(col = "grey90")
}
dev.off()

# 6c. Back-cast
png("results/fig3_backcast.png", width = 1100, height = 560, res = 130)
par(mar = c(4, 4, 3, 1))
bc <- backcast[backcast$dimension %in% DIMS, ]
xs <- rep(1:3, each = 3) + rep(c(-0.2, 0, 0.2), 3)
plot(xs, bc$point, ylim = c(0, 100), xlim = c(0.5, 3.5), xaxt = "n", pch = c(15, 16, 17),
     col = cols[bc$dimension], xlab = "", ylab = "% in 2020",
     main = "Back-cast: 2020 predicted from 1996-2011 data vs. actual 2020", cex.main = 1)
arrows(xs, bc$low, xs, bc$high, angle = 90, code = 3, length = 0.03, col = cols[bc$dimension])
obs <- by_wave[by_wave$dimension %in% DIMS & by_wave$year == 2020, ]
segments((1:3) - 0.35, obs$share, (1:3) + 0.35, obs$share, lwd = 3)
axis(1, at = 1:3, labels = c("Believing", "Belonging", "Practice"))
legend(2.45, 78, c("A cohort replacement", "B cohort + trend", "C aggregate trend", "actual 2020"),
       pch = c(15, 16, 17, NA), lty = c(NA, NA, NA, 1), lwd = c(NA, NA, NA, 3), bty = "n", cex = 0.8)
grid(col = "grey90")
dev.off()

print(by_wave); print(backcast); print(forecast); print(summary_tab)
