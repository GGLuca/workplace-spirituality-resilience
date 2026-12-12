# Spirituality and resilient behavior at work: measurement invariance
#
# Re-run of the invariance analysis reported in Tables 1 and 2, now with the
# Romanian resilience items in the same order as in Germany and the US
# (R/01_data.R). The 2022 analysis (Mplus, by a colleague) compared six of the
# eight Romanian items with different items in the other countries.
#
# Same steps as the original:
#   1. baseline one-factor CFA per scale on the pooled data (Table 1):
#      a simple model, and a "best baseline" model with a few error correlations
#   2. alignment across the three countries (Asparouhov & Muthén, 2014),
#      here with sirt instead of Mplus (Table 2)
#
# Reads Data/joint_data.csv (made from the raw files by R/01_data.R).
# Runs in about a minute.
# Results go to Models/invariance.rds, which the manuscript reads.


# Setup -------------------------------------------------------------------

library(tidyverse)
library(lavaan)
library(sirt)

set.seed(2026)

joint_data <- read_csv("Data/joint_data.csv", show_col_types = FALSE) %>% 
  mutate(country = factor(country, levels = c("Romania", "Germany", "USA")))

nrow(joint_data)            # expected: 1018
table(joint_data$country)   # expected: Romania 510, Germany 240, USA 268

# The 8 resilience items shared by all countries (US items 9-16 are not used)
rbw_items  <- c("rbw_1", "rbw_2", "rbw_3", "rbw_4",
                "rbw_5", "rbw_6", "rbw_7", "rbw_8")

saws_items <- c("saws_1",  "saws_2",  "saws_3",  "saws_4",  "saws_5",  "saws_6",
                "saws_7",  "saws_8",  "saws_9",  "saws_10", "saws_11", "saws_12",
                "saws_13", "saws_14", "saws_15", "saws_16", "saws_17", "saws_18")


# 1. Baseline CFA per scale (Table 1) -----------------------------------------

# One factor, maximum likelihood, complete cases: the same choices that
# reproduce the 2022 Table 1 exactly (checked 11 Dec 2026).
fit_indices <- c("chisq", "df", "cfi", "tli", "rmsea", "srmr")

# Simple model: one factor, no error correlations
one_factor <- function(items) {
  paste("f =~", paste(items, collapse = " + "))
}

# Best baseline model: add error correlations one at a time, each time the one
# with the largest modification index, as many as in the original analysis
# (3 for RBW, 5 for SAWS)
add_error_correlations <- function(items, n_corr) {
  model <- one_factor(items)
  added <- c()
  for (k in seq_len(n_corr)) {
    fit <- cfa(model, data = joint_data, estimator = "ML", missing = "listwise")
    mi  <- modindices(fit, sort. = TRUE) %>%
      filter(op == "~~", lhs %in% items, rhs %in% items, lhs != rhs)
    new   <- paste(mi$lhs[1], "~~", mi$rhs[1])
    added <- c(added, new)
    model <- paste(model, new, sep = "\n")
  }
  list(model = model, added = added)
}

## Resilience (RBW) ----------------------------------------------------------

rbw_simple   <- cfa(one_factor(rbw_items), data = joint_data,
                    estimator = "ML", missing = "listwise")
rbw_baseline <- add_error_correlations(rbw_items, n_corr = 3)
rbw_best     <- cfa(rbw_baseline$model, data = joint_data,
                    estimator = "ML", missing = "listwise")

rbw_baseline$added   # which error correlations were added

## Spirituality (SAWS) -------------------------------------------------------

saws_simple   <- cfa(one_factor(saws_items), data = joint_data,
                     estimator = "ML", missing = "listwise")
saws_baseline <- add_error_correlations(saws_items, n_corr = 5)
saws_best     <- cfa(saws_baseline$model, data = joint_data,
                     estimator = "ML", missing = "listwise")

saws_baseline$added

## Table 1 ---------------------------------------------------------------------

table1 <- tibble(
  scale  = c("RBW", "SAWS"),
  n      = c(length(rbw_items), length(saws_items)),
  simple = list(fitMeasures(rbw_simple,  fit_indices), fitMeasures(saws_simple, fit_indices)),
  best   = list(fitMeasures(rbw_best,    fit_indices), fitMeasures(saws_best,   fit_indices)),
  n_corr = c(3, 5))

table1$simple
table1$best


# 2. Reliability per country (Table 2, first column) -------------------------

# Cronbach's alpha in each country; Table 2 reports the median and the range
alpha_by_country <- function(items) {
  joint_data %>%
    group_by(country) %>%
    group_map(~ psych::alpha(select(.x, all_of(items)))$total$raw_alpha) %>%
    unlist()
}

rbw_alpha  <- alpha_by_country(rbw_items)
saws_alpha <- alpha_by_country(saws_items)

round(rbw_alpha, 2)    # Romania, Germany, USA
round(saws_alpha, 2)


# 3. Alignment (Table 2) ------------------------------------------------------

# Step 1: a one-factor model in each country separately (factor mean 0,
# variance 1), which gives one loading and one intercept per item and country.
# Step 2: alignment finds the factor means and variances that make these
# loadings and intercepts as similar as possible across countries.
# align.pow = .25 corresponds to the Mplus alignment (sirt documentation).

align_scale <- function(items) {
  dat <- joint_data %>%
    select(country, all_of(items)) %>%
    drop_na()
  config <- invariance_alignment_cfa_config(dat = select(dat, all_of(items)),
                                            group = dat$country)
  aligned <- invariance.alignment(lambda    = config$lambda,
                                  nu        = config$nu,
                                  align.pow = c(0.25, 0.25))
  # Which parameters count as invariant: tolerance of .40 for loadings and
  # .20 for intercepts (the values used in the sirt documentation)
  constrained <- invariance_alignment_constraints(aligned,
                                                  lambda_parm_tol = 0.40,
                                                  nu_parm_tol     = 0.20)
  list(config = config, aligned = aligned, constrained = constrained)
}

rbw_align  <- align_scale(rbw_items)
saws_align <- align_scale(saws_items)

summary(rbw_align$aligned)
summary(rbw_align$constrained)
summary(saws_align$aligned)
summary(saws_align$constrained)


# Save ------------------------------------------------------------------------

write_rds(list(table1     = table1,
               rbw_added  = rbw_baseline$added,
               saws_added = saws_baseline$added,
               rbw_alpha  = rbw_alpha,
               saws_alpha = saws_alpha,
               rbw_align  = rbw_align,
               saws_align = saws_align),
          "Models/invariance.rds")
