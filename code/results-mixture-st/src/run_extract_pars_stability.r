args <- commandArgs(trailingOnly = TRUE)


get_args <- function(...) {
  # Capture the arguments as a list
  args <- list(...)
  
  # Convert the list to numeric and calculate the sum
  file_list <- unlist(args)
  names(file_list) <- NULL

  return(file_list)
}

file_list <- get_args(... = args)

if (length(file_list) < 4) {
  stop("Usage: 
  Rscript script.R  <stanfit>
                    <...>
                    <utils_func>
                    <output_file>")
}


#-------------------------
# Read the args
#-------------------------

func_file <- args[4]
QIofMCMC <- local({
  source(func_file, local = TRUE)
  get("QIofMCMC")
})

betas <- list()
betas_m <- list()
betas_ci_low <- list()
betas_ci_high <- list()
for (i in 1:3){
  stanfit <- readRDS(file_list[i])
  samples <- as.matrix(stanfit)
  rm(stanfit)
  parnames <- colnames(samples)
  matching_parnames <- parnames[grep(paste("mu_beta_rho", collapse = "|"), parnames)]
  matching_parnames <- c("phi", matching_parnames)
  betas[[i]] <- samples[, matching_parnames]
  betas_m[[i]] <- colMeans(samples[, matching_parnames])
  betas_ci_low[[i]]  <- numeric(length(matching_parnames))
  betas_ci_high[[i]] <- numeric(length(matching_parnames))
  for (j in 1:length(matching_parnames)){
    betas_ci_low[[i]][j] <- QIofMCMC(samples[, matching_parnames[j]], .89)[1]
    betas_ci_high[[i]][j] <- QIofMCMC(samples[, matching_parnames[j]], .89)[2]
  }
}





output_file <- file_list[[length(file_list)]]

output <- list(
  betas=betas,
  betas_m= betas_m,
  betas_ci_low=betas_ci_low,
  betas_ci_high=betas_ci_high
  )
#-------------------------
# Save
#-------------------------

saveRDS(output, file = output_file)
