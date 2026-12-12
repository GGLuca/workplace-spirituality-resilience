# Codebook: joint_data.csv

1,018 rows (Romania 510, Germany 240, United States 268), one per participant. Empty cells = missing.

| Column | Meaning | Values |
|---|---|---|
| `country` | Sample | Romania, Germany, USA (Romania is the reference group in the models) |
| `age` | Age in years | |
| `gender` | Gender | 1 = male, 2 = female |
| `saws_1` … `saws_18` | Spirit at Work Scale items (Kinjerski & Skrypnick, 2006) | 1 = completely untrue … 6 = completely true |
| `rbw_1` … `rbw_8` | Resilient Behavior at Work items (Soucek et al., 2015), in the same order in all three countries | 1 = does not apply at all … 7 = applies completely |
| `rbw_9` … `rbw_16` | Extra items of the 16-item RBW version (US sample only) | as above |
| `spirituality` | Mean of the 18 SAWS items | 1–6 |
| `resilience` | Mean of the RBW items (8 items in Romania and Germany, 16 in the USA) | 1–7 |
| `spi_s` | `spirituality`, standardized within each country | z-score |
| `res_s` | `resilience`, standardized within each country | z-score |
