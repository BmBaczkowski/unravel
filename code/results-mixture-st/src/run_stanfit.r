args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 6) {
  stop("Usage: 
  Rscript script.R  <mdl_file>
                    <data_file>
                    <parnames_file>
                    <STS>
                    <PRIOR|POSTERIOR|LARGE
                    <output_file>")
}

require(rstan)


#-------------------------
# Read the args
#-------------------------

model_file <- args[1]
data_file <- args[2]
parnames_file <- args[3]
sts <- as.numeric(args[4])
mdl_type <- args[5]
output_file <- args[6]

#-------------------------
# Load 
#-------------------------

data <- readRDS(data_file)
mdl <- readRDS(model_file)
parnames <- local({
  source(parnames_file, local = TRUE)
  get("parnames")
})

#-------------------------
# RUN
#-------------------------

if (mdl_type == "PRIOR"){
  n_iter <- 5e3
  stanfit <- sampling(
      mdl, 
      data = data[['dat']][[sts]], 
      pars = parnames, 
      iter = n_iter, 
      thin = 1,
      chains = 4, 
      cores = parallel::detectCores(),
      seed = 12345, 
      init = "random", 
      algorithm = "Fixed_param"
    )
} else if (mdl_type == "POSTERIOR"){
  n_thin <- 1
  n_iter <- 1e3 * n_thin
  n_burnin <- 1e3 * n_thin
  stanfit <- sampling(
      mdl, 
      data = data[['dat']][[sts]], 
      pars = parnames, 
      iter = n_iter + n_burnin, 
      warmup = n_burnin,
      thin = n_thin,
      chains = 4, 
      cores = parallel::detectCores(),
      seed = 12345, 
      init = "random", 
      algorithm = "NUTS"
    )
} else if (mdl_type == "LARGE"){
  n_thin <- 2
  n_iter <- 1e4 * n_thin
  n_burnin <- 1e3 * n_thin
  stanfit <- sampling(
      mdl, 
      data = data[['dat']][[sts]],
      pars = parnames, 
      iter = n_iter + n_burnin, 
      warmup = n_burnin,
      thin = n_thin,
      chains = 4, 
      cores = parallel::detectCores(),
      seed = 12345, 
      init = "random", 
      algorithm = "NUTS"
    )
}

#-------------------------
# Save
#-------------------------

saveRDS(stanfit, file = output_file)
