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


elpd_subject <- NULL
for (i in seq_along(gqs_files)) {
  print(i)
  sub_id_olditems <- data[[i]]$data_test$sub_id_olditems
  sub_id_newitems <- data[[i]]$data_test$sub_id_newitems
  sub_id_items <- c(sub_id_olditems, sub_id_newitems)
  ids <- unique(sub_id_olditems)
  
  gqs <- readRDS(gqs_files[[i]])
  loglik <- as.matrix(extract_log_lik(gqs, "log_lik"))

  elpd_subject_ <- matrix(NA, nrow = nrow(loglik), ncol = length(ids))

  for (j in seq_along(ids)) {
    indx <- which(ids[j] == sub_id_items)
    elpd_subject_[, j] <- rowSums(loglik[, indx])
  }

  colnames(elpd_subject_) <- kfold[which(kfold$fold==i), "sub_id"] %>% pull()
  elpd_subject <- cbind(elpd_subject, elpd_subject_)
}

elpd_subject <- apply(elpd_subject, 2, function(v) {
  log(mean(exp(v)))
})

#-------------------------
# Save
#-------------------------

saveRDS(elpd_subject, file = output_file)
