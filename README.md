# Personal Workplace Spirituality and Resilient Behavior at Work

Data, analysis code and Electronic Supplementary Material (ESM) for:

> David, I., Iliescu, D., Soucek, R., & Gunnesch-Luca, G. (2026). *Personal workplace spirituality and resilient behavior at work: A cross-cultural Bayesian study* [Manuscript submitted for publication].

Preprint: [link to follow]

Data and code (archived on Zenodo): [https://doi.org/10.5281/zenodo.25147157](https://doi.org/10.5281/zenodo.25147157)

## What the study does

Employees from Romania (*n* = 510), Germany (*n* = 240) and the United States (*n* = 268) completed the Spirit at Work Scale (SAWS) and the Resilient Behavior at Work Scale (RBW). We tested measurement invariance for both scales (alignment method) and estimated, with Bayesian linear regression, how strongly workplace spirituality is associated with resilient behavior, and whether this link differs between countries.

## Contents

| Path | What it is |
|---|---|
| `manuscript.qmd` | The paper (Quarto, apaquarto). Renders to PDF and Word. |
| `references.bib` | References. |
| `landscape.lua` | Puts the wide tables on landscape pages in the PDF. |
| `_extensions/` | The apaquarto extension (version 7.0.2). |
| `Data/joint_data.csv` | The analysis data set: one row per participant. |
| `Data/codebook.md` | What each column means. |
| `Data/sample_description.rds` | Group counts and percentages for the sample description in the Method section (no individual data). |
| `R/02_models.R` | Multiple imputation and the three regression models. |
| `R/03_invariance.R` | Confirmatory factor analyses and measurement invariance (alignment). |
| `R/04_summaries.R` | R², posterior intervals, equivalence test and figure draws from the fitted models. |
| `R/apa_tbl.R` | Helper for APA tables in PDF and Word. |
| `Models/` | Small saved results: imputations, convergence diagnostics, invariance results, model summaries, prior-only model. |
| `ESM/esm.qmd`, `ESM/esm.html` | The ESM: software, priors, convergence, posterior predictive check, prior sensitivity, session information. Open `esm.html` in a browser to read it without R. |

`Data/joint_data.csv` contains everything the models use.

## How to reproduce

You need R (we used 4.6.2), Quarto, and CmdStan (we used 2.40.0) with the R packages listed in the ESM (Session Information).

1. Open `workplace-spirituality-resilience.Rproj`.
2. Render the paper: `quarto render manuscript.qmd`. It reads the saved results in `Models/`, so no model has to be fitted first.

3. To redo the analyses from the data: run `R/02_models.R` (imputation and the three models; the fits, 100–130 MB each, are too large for GitHub), then `R/04_summaries.R` (R², intervals and figure draws from the fits), and `R/03_invariance.R` (measurement invariance).

4. Render the ESM: `quarto render ESM/esm.qmd` (needs the model fits from step 3).

Seeds are fixed (2026).

## Licence

Code: MIT. Data, text and figures: CC BY 4.0. Please cite the paper when you use them.

## Contact

George Gunnesch-Luca, Faculty of Psychology and Educational Sciences, University of Bucharest.
