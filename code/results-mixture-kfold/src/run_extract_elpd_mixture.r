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

if (length(file_list) < 3) {
  stop("Usage: 
  Rscript script.R  <data>
                    <gqs_mdl>
                    <...>
                    <output_file>")
}


#-------------------------
# Read the args
#-------------------------

data_file <- file_list[1]
gqs_files <- file_list[2:(length(file_list) - 1)]
output_file <- file_list[[length(file_list)]]

#-------------------------
# Load 
#-------------------------
require(rstan)
require(loo)
require(dplyr)


data_list <- readRDS(data_file)
data <- data_list$dat
kfold <- data_list$kfold

elpd_mix_subject <- NULL
elpd_c1_subject <- NULL
elpd_c2_subject <- NULL
for (i in seq_along(gqs_files)) {

  sub_ids <- kfold[which(kfold$fold==i), "sub_id"] %>% pull()
  gqs <- readRDS(gqs_files[[i]])
  ll_mixture <- as.matrix(extract_log_lik(gqs, "ll_mixture"))
  colnames(ll_mixture) <- sub_ids
  ll_c1 <- as.matrix(extract_log_lik(gqs, "ll_c1"))
  colnames(ll_c1) <- sub_ids
  ll_c2 <- as.matrix(extract_log_lik(gqs, "ll_c2"))
  colnames(ll_c2) <- sub_ids

  elpd_mix_subject <- cbind(elpd_mix_subject, ll_mixture)
  elpd_c1_subject <- cbind(elpd_c1_subject, ll_c1)
  elpd_c2_subject <- cbind(elpd_c2_subject, ll_c2)
}


elpd_mix_subject <- apply(elpd_mix_subject, 2, function(v) {
  log(mean(exp(v)))
})
elpd_c1_subject <- apply(elpd_c1_subject, 2, function(v) {
  log(mean(exp(v)))
})
elpd_c2_subject <- apply(elpd_c2_subject, 2, function(v) {
  log(mean(exp(v)))
})

output = list(
    elpd_mix_subject = elpd_mix_subject,
    elpd_c1_subject = elpd_c1_subject,
    elpd_c2_subject = elpd_c2_subject
)
#-------------------------
# Save
#-------------------------

saveRDS(output, file = output_file)
