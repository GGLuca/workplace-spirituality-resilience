# Spirituality and resilient behavior at work: re-run of the three models
#
# Same setup as the 2022 models (settings read from the saved 2022
# fits on 11 Dec 2026), with two data fixes from R/01_data.R:
#   - the US participant who declined consent is no longer in the data
#   - the Romanian resilience items are in the same order as in DE and US
#     (they enter the imputation as predictors)
#
# Reads Data/joint_data.csv (made from the raw files by R/01_data.R).
#
# Runtime: about 4 minutes on a desktop computer (3 models x 100 imputations).
# brms prints "Fitting imputed model 1 ... 100" for each model, so you can
# follow the progress. Fitted models are saved to Models/ as they finish;
# running the script again loads them instead of refitting (delete
# Models/model1.rds etc. to fit again).


# Setup -------------------------------------------------------------------

library(tidyverse)
library(mice)
library(brms)       # backend: cmdstanr
library(posterior)  # convergence diagnostics per imputed data set

joint_data <- read_csv("Data/joint_data.csv", show_col_types = FALSE) %>% 
  mutate(country = factor(country, levels = c("Romania", "Germany", "USA")))

nrow(joint_data)            # expected: 1018
table(joint_data$country)   # expected: Romania 510, Germany 240, USA 268

# Romania is the reference country (first factor level), as in 2022
levels(joint_data$country)  # expected: "Romania" "Germany" "USA"


# Missing data imputation -------------------------------------------------

# The same variables as in 2022: age, gender, country, the two standardized
# scale scores and the 8 resilience items shared by all three countries.
# (2022 also included the row number as a predictor by accident; left out.)
imp_data <- joint_data %>%
  select(age, gender, country, spi_s, res_s,
         rbw_1, rbw_2, rbw_3, rbw_4, rbw_5, rbw_6, rbw_7, rbw_8)

# How much is missing, per variable
colSums(is.na(imp_data))

# 100 imputed data sets, as in 2022. The 2022 run had no seed; this one has,
# so the imputations can be reproduced.
imp <- mice(imp_data,
            m     = 100,
            seed  = 2026,
            print = FALSE)

# Check: no missing values left in the first imputed data set
sum(is.na(complete(imp, 1)))   # expected: 0

write_rds(imp, "Models/imputations.rds")


# Models ------------------------------------------------------------------

# Priors as in 2022 (and as described in the Method section):
# N(0, 3) for the coefficients and the intercept, Cauchy(0, 2.5) for sigma.
# 4 chains x 6000 iterations (2000 warmup) per imputed data set.
# file = ... saves each model when it is done; if the file exists, it is
# loaded instead of fitted again.

## Model 1: spirituality only ----------------------------------------------

model1 <- brm_multiple(
  bf(res_s ~ spi_s),
  family      = gaussian,
  prior       = c(set_prior("normal(0,3)",   class = "b"),
                  set_prior("normal(0,3)",   class = "Intercept"),
                  set_prior("cauchy(0,2.5)", class = "sigma")),
  iter        = 6000,
  warmup      = 2000,
  chains      = 4,
  cores       = 4,
  backend     = "cmdstanr",
  adapt_delta = 0.95,
  seed        = 2026,
  refresh     = 0,   # no sampler output, only "Fitting imputed model ..."
  file        = "Models/model1",
  data        = imp)

## Model 2: spirituality + country -----------------------------------------

model2 <- brm_multiple(
  bf(res_s ~ spi_s + country),
  family      = gaussian,
  prior       = c(set_prior("normal(0,3)",   class = "b"),
                  set_prior("normal(0,3)",   class = "Intercept"),
                  set_prior("cauchy(0,2.5)", class = "sigma")),
  iter        = 6000,
  warmup      = 2000,
  chains      = 4,
  cores       = 4,
  backend     = "cmdstanr",
  adapt_delta = 0.95,
  seed        = 2026,
  refresh     = 0,
  file        = "Models/model2",
  data        = imp)

## Model 3: spirituality x country -----------------------------------------

model3 <- brm_multiple(
  bf(res_s ~ country * spi_s),
  family      = gaussian,
  prior       = c(set_prior("normal(0,3)",   class = "b"),
                  set_prior("normal(0,3)",   class = "Intercept"),
                  set_prior("cauchy(0,2.5)", class = "sigma")),
  iter        = 6000,
  warmup      = 2000,
  chains      = 4,
  cores       = 4,
  backend     = "cmdstanr",
  adapt_delta = 0.95,
  seed        = 2026,
  refresh     = 0,
  file        = "Models/model3",
  data        = imp)


# Convergence -------------------------------------------------------------

# R-hat over all 400 chains pooled is not meaningful: the imputed data sets
# differ, so their chains differ on purpose. Convergence is checked within
# each imputed data set. brms 2.18 stored these values ($rhats); newer brms
# does not, so we compute them: chains 1-4 belong to imputed data set 1,
# chains 5-8 to set 2, and so on. (Checked on the 2022 Model 3: same values
# as the stored ones, within 0.001.)

## R-hat and ESS per imputed data set --------------------------------------

diagnostics <- function(model) {
  draws <- as_draws_array(model)
  out   <- list()
  for (i in 1:100) {
    chains_i <- (4 * (i - 1) + 1):(4 * i)
    out[[i]] <- draws %>% 
      subset_draws(chain = chains_i) %>% 
      summarise_draws(rhat, ess_bulk, ess_tail) %>% 
      mutate(imputation = i)
  }
  bind_rows(out)
}

diag1 <- diagnostics(model1)
diag2 <- diagnostics(model2)
diag3 <- diagnostics(model3)

# Worst values over all parameters and imputed data sets
# (R-hat should be below 1.01, ESS above 400)
max(diag1$rhat)       # expected: < 1.01
max(diag2$rhat)       # expected: < 1.01
max(diag3$rhat)       # expected: < 1.01
min(diag3$ess_bulk)   # expected: > 400
min(diag3$ess_tail)   # expected: > 400

# Saved for the ESM (BARG: convergence per imputed data set)
write_rds(list(model1 = diag1, model2 = diag2, model3 = diag3),
          "Models/diagnostics.rds")

## Divergent transitions ----------------------------------------------------

np1 <- nuts_params(model1)
np2 <- nuts_params(model2)
np3 <- nuts_params(model3)

sum(np1$Value[np1$Parameter == "divergent__"])   # expected: 0
sum(np2$Value[np2$Parameter == "divergent__"])   # expected: 0
sum(np3$Value[np3$Parameter == "divergent__"])   # expected: 0


# Compare with 2022 -------------------------------------------------------

# The estimates should be very close to the 2022 run. 2022 Model 3:
#   spi_s 0.431, countryGermany:spi_s -0.009, countryUnitedStates:spi_s -0.016
# (here the US coefficient is called countryUSA)
round(fixef(model3), 3)

# Versions used, for the Method section
model3$version
