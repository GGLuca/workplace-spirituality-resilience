# Spirituality and resilient behavior at work: summaries of the fitted models
#
# Computes once everything the manuscript reports from the three models:
# R-squared, the LOO R-squared, posterior medians and 89% HDIs (Table 3), the
# equivalence test (ROPE) and the draws for Figure 1. The manuscript then only
# reads the small file Models/summaries.rds, so rendering takes seconds instead
# of loading the large model files and recomputing R-squared every time.
#
# Reads:  Models/model1.rds, model2.rds, model3.rds, imputations.rds
#         (all from R/02_models.R)
# Writes: Models/summaries.rds
#
# Run it again only after R/02_models.R has been run again.
# Runtime: about 10-15 minutes, almost all of it R-squared (progress bars).


# Setup -------------------------------------------------------------------

library(tidyverse)
library(mice)
library(brms)
library(bayestestR)

imp <- read_rds("Models/imputations.rds")


# R-squared, pooled over the imputed data sets -------------------------------

# bayes_R2() on a multiple-imputation model would use only the first imputed
# data set. So R-squared is computed within each imputed data set, with that
# set's own draws (chains 4i-3 to 4i = draws 16000(i-1)+1 to 16000i; 40 random
# draws each), and the 100 x 40 values are pooled.
pooled_r2 <- function(model, label) {
  message("R-squared for ", label)
  bar <- txtProgressBar(min = 0, max = 100, style = 3)
  set.seed(2026)
  out <- c()
  for (i in 1:100) {
    ids <- sample(((i - 1) * 16000 + 1):(i * 16000), 40)
    r   <- bayes_R2(model, newdata = complete(imp, i), draw_ids = ids, summary = FALSE)
    out <- c(out, r)
    setTxtProgressBar(bar, i)
  }
  close(bar)
  out
}


# Posterior median and 89% HDI of each coefficient and sigma (Table 3) -------

estimates <- function(model) {
  draws <- as_draws_df(model) %>%
    as_tibble() %>%
    select(starts_with("b_"), sigma)
  tibble(variable = names(draws),
         est      = sapply(draws, median),
         lo       = sapply(draws, function(x) hdi(x, ci = 0.89)$CI_low),
         hi       = sapply(draws, function(x) hdi(x, ci = 0.89)$CI_high))
}


# Model 1 -----------------------------------------------------------------

model1 <- read_rds("Models/model1.rds")

# Posterior median and 89% interval of the spirituality effect
fixef_model1 <- fixef(model1, robust = TRUE, probs = c(0.055, 0.945))

# Share of the posterior above 0 and above 0.30 (the text says: all of it
# above 0, virtually all of it above 0.30)
b_spi <- as_draws_df(model1, variable = "b_spi_s")$b_spi_s
share_spi <- c(above_0    = mean(b_spi > 0),
               above_0.30 = mean(b_spi > 0.30))
share_spi

r2_model1        <- pooled_r2(model1, "Model 1")
estimates_model1 <- estimates(model1)
rm(model1, b_spi)


# Model 2 -----------------------------------------------------------------

model2 <- read_rds("Models/model2.rds")

r2_model2        <- pooled_r2(model2, "Model 2")
estimates_model2 <- estimates(model2)
rm(model2)


# Model 3 -----------------------------------------------------------------

model3 <- read_rds("Models/model3.rds")

r2_model3        <- pooled_r2(model3, "Model 3")
estimates_model3 <- estimates(model3)

# LOO-adjusted R-squared, on the first imputed data set with its own 16000
# draws (less than 1% of the data are imputed)
loo_r2_model3 <- loo_R2(model3, newdata = complete(imp, 1), draw_ids = 1:16000)

# Equivalence test (H2), HDI + ROPE rule (Kruschke, 2018): share of the 89%
# HDI of each interaction inside the ROPE of +-0.10. ci_method = "HDI" must be
# set: for brms models bayestestR uses equal-tailed intervals by default.
rope <- equivalence_test(model3, range = c(-0.10, 0.10), ci = 0.89,
                         ci_method = "HDI", parameters = ":spi_s") %>%
  as.data.frame() %>%
  remove_rownames() %>%   # bayestestR returns row names "1", "2"
  column_to_rownames("Parameter")

# Draws for Figure 1: 40000 random draws, the three slope parameters
set.seed(2026)
figure_draws <- as_draws_df(model3) %>%
  as_tibble() %>%
  slice_sample(n = 40000) %>%
  select(b_spi_s, `b_countryGermany:spi_s`, `b_countryUSA:spi_s`)

rm(model3)


# Save --------------------------------------------------------------------

summaries <- list(fixef_model1  = fixef_model1,
                  share_spi     = share_spi,
                  r2            = list(model1 = r2_model1,
                                       model2 = r2_model2,
                                       model3 = r2_model3),
                  loo_r2_model3 = loo_r2_model3,
                  estimates     = list(model1 = estimates_model1,
                                       model2 = estimates_model2,
                                       model3 = estimates_model3),
                  rope          = rope,
                  figure_draws  = figure_draws)

write_rds(summaries, "Models/summaries.rds")

# expected (as in the manuscript): median R-squared
round(sapply(summaries$r2, median), 2)
