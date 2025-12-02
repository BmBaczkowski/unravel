require(glue)

readme <- glue("

# Info

Baseline vs. mixture recognition models were compared using 5-fold cross validation. 
We conducted 5-fold cross-validation, stratifying the folds by subject and study to ensure balanced representation across splits. For each fold, models were fit to 80% of the data and evaluated on the remaining 20%. We computed the estimated expected log predictive density (ELPD) using the `loo` package in R, which aggregates the log predictive densities from held-out observations across all folds. This approach provides an out-of-sample estimate of each model's predictive accuracy. Model comparisons were based on differences in cross-validated ELPD, with higher values indicating better predictive performance. Baseline model ELPD is computed using results in `results-mdl-kfold`.

## Directory structure

```plaintext
.
├── CHANGES
├── README.md
├── dataset_description.json
├── task-recognition_desc-2HT_1_holdout_stanfit.rds
├── task-recognition_desc-2HT_1_posterior_stanfit.rds
├── task-recognition_desc-2HT_2_holdout_stanfit.rds
├── task-recognition_desc-2HT_2_posterior_stanfit.rds
├── task-recognition_desc-2HT_3_holdout_stanfit.rds
├── task-recognition_desc-2HT_3_posterior_stanfit.rds
├── task-recognition_desc-2HT_4_holdout_stanfit.rds
├── task-recognition_desc-2HT_4_posterior_stanfit.rds
├── task-recognition_desc-2HT_5_holdout_stanfit.rds
├── task-recognition_desc-2HT_5_posterior_stanfit.rds
├── task-recognition_desc-2HT_basevsmix_elpd.rds
├── task-recognition_desc-2HT_holdout_stanmodel.rds
├── task-recognition_desc-2HT_posterior_stanmodel.rds
├── task-recognition_desc-2HTbase_elpd.rds
└── task-recognition_desc-2HTmix_elpd.rds
```

### File identifiers

| **Identifier** | **Description** |
| --- | --- |
| 2HTbase | files relevant for the baseline two-high-threshold model |
| 2HTmix | files relevant for the mixture two-high-threshold model |
| standata | data structure needed for STAN model after k-fold split|
| holdout_stanfit | MCMC samples after fiting STAN model to test data of each fold |
| posterior_stanfit | MCMC samples after fiting STAN model to training data of each fold |
| stanmodel | compiled STAN model |
| elpd | model comparison based on predictive performance |


### File extensions

| extension | comment |
| --- | --- |
| `.rds` | single `R` object; use `readRDS()` to load |
| `.txt` | text file |

")