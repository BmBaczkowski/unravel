require(glue)

readme <- glue("

# Info

This model implements a hierarchical Bayesian latent mixture framework to identify latent subgroups of participants in memory recognition based on old-new judgment data. The model assumes that each participant belongs probabilistically to one of two latent classes via a Bernoulli distribution with a mixing proportion $\\phi$. Each of the two latent classes  was defined by distinct group-level mean vectors for the $\\beta$ weights. 

## Bayesian Hierarchical Mixture Model

Reference graphical model representation for two-high-threshold model.
<a href='../docs-mdl/mdl_2HT_mixture.pdf' target='_blank'>View graphical model (pdf file).</a>


## Directory structure

```plaintext
.
├── 2HT_mixture_vs_CR.pdf
├── CHANGES
├── README.md
├── dataset_description.json
├── task-recognition_desc-2HT_posterior_large_stanfit.pdf
├── task-recognition_desc-2HT_posterior_large_stanfit.rds
├── task-recognition_desc-2HT_posterior_large_stanfit.txt
├── task-recognition_desc-2HT_posterior_large_stanfit_pred1.pdf
├── task-recognition_desc-2HT_posterior_large_stanfit_pred2.pdf
├── task-recognition_desc-2HT_stanmodel.rds
```

### File identifiers

| **Identifier** | **Description** |
| --- | --- |
| 2HT | files relevant for two-high-threshold model |
| stanmodel | compiled STAN model |
| stanfit | MCMC samples after fiting STAN model |
| posterior | model / samples after seeing the data |
| pred | posterior predictive data |
| large | increased number of MCMC samples |
| 2HT_mixture_vs_CR | distribution of rho values from mixture 2HT vs. corrected recognition scores |



### File extensions

| extension | comment |
| --- | --- |
| `.rds` | single `R` object; use `readRDS()` to load |
| `.txt` | text file |


")