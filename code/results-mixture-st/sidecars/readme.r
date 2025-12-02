require(glue)

readme <- glue("

# Info

The mixture model is fitted to individual studies that compose the full dataset. 


## Directory structure

```plaintext
.
├── CHANGES
├── README.md
├── dataset_description.json
├── task-recognition_desc-2HT_2_posterior_large_stanfit.rds
├── task-recognition_desc-2HT_2_posterior_large_stanfit.txt
├── task-recognition_desc-2HT_3_posterior_large_stanfit.rds
├── task-recognition_desc-2HT_3_posterior_large_stanfit.txt
├── task-recognition_desc-2HT_4_posterior_large_stanfit.rds
├── task-recognition_desc-2HT_4_posterior_large_stanfit.txt
├── task-recognition_desc-2HT_posterior_large_pars_stab.pdf
├── task-recognition_desc-2HT_posterior_large_pars_stab.rds
├── task-recognition_desc-2HT_stanmodel.rds
└── task-recognition_standata.rds
```

### File identifiers

| **Identifier** | **Description** |
| --- | --- |
| stanmodel | compiled STAN model |
| stanfit | MCMC samples after fiting STAN model |
| pars_stab | MCMC samples of paramters of interest to check their stability |
| large | increased number of MCMC samples |


### File extensions

| extension | comment |
| --- | --- |
| `.rds` | single `R` object; use `readRDS()` to load |
| `.txt` | text file |


")