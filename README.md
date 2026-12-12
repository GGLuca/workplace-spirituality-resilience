# Personal Workplace Spirituality and Resilient Behavior at Work

Data, analysis code and Electronic Supplementary Material (ESM) for:

> David, I., Iliescu, D., Soucek, R., & Gunnesch-Luca, G. (2026). *Personal workplace spirituality and resilient behavior at work: A cross-cultural Bayesian study* [Manuscript submitted for publication].

Preprint: [link to follow]
Archived version (Zenodo DOI): [link to follow]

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
| `R/apa_tbl.R` | Helper for APA tables in PDF and Word. |
| `Models/` | Small saved results: imputations, convergence diagnostics, invariance results, prior-only model. |
| `ESM/esm.qmd`, `ESM/esm.html` | The ESM: software, priors, convergence, posterior predictive check, prior sensitivity, session information. Open `esm.html` in a browser to read it without R. |

`Data/joint_data.csv` contains everything the models use.

## How to reproduce

You need R (we used 4.6.2), Quarto, and CmdStan (we used 2.40.0) with the R packages listed in the ESM (Session Information).

1. Open `workplace-spirituality-resilience.Rproj`.
2. Run `R/02_models.R`. It imputes the missing values (100 data sets) and fits the three models. 

It writes `Models/model1.rds`, `model2.rds` and `model3.rds`. These fits (100–130 MB each) are too large for GitHub, so you make them yourself.

3. Optional: run `R/03_invariance.R`. Its result, `Models/invariance.rds`, is already included.

4. Render the paper: `quarto render manuscript.qmd`

5. Render the ESM: `quarto render ESM/esm.qmd`

Seeds are fixed (2026).

## Licence

Code: MIT. Data, text and figures: CC BY 4.0. Please cite the paper when you use them.

## Contact

George Gunnesch-Luca, Faculty of Psychology and Educational Sciences, University of Bucharest.
