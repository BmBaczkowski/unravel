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

if (length(file_list) > 3) {
  stop("Usage: 
  Rscript script.R  <ll_base>
                    <ll_mix>
                    <output_file>")
}


#-------------------------
# Read the args
#-------------------------

elpd_base <- readRDS(file_list[1])
elpd_mix <- readRDS(file_list[2])


diff_elpd_mdl_vs_mix_sub <- elpd_mix$elpd_mix_subject - elpd_base

# Total difference in predictive fit
diff_elpd_mdl_vs_mix <- sum(diff_elpd_mdl_vs_mix_sub)

# Standard error of that difference
diff_elpd_mdl_vs_mix_se <- sqrt(sum((diff_elpd_mdl_vs_mix_sub - mean(diff_elpd_mdl_vs_mix_sub))^2))
elpd_mdl_vs_mix_z <- diff_elpd_mdl_vs_mix / diff_elpd_mdl_vs_mix_se


elpd_comp <- list(
  sum(elpd_mix$elpd_mix_subject),
  sum(elpd_base),
  diff_elpd_mdl_vs_mix, 
  diff_elpd_mdl_vs_mix_se,
  elpd_mdl_vs_mix_z
  )
names(elpd_comp) <- c("elpd_mix", "elpd_mdl", "delta_elpd", "se", "z")

sub_ids <- as.numeric(names(elpd_base))


output_file <- file_list[[length(file_list)]]

output <- list(
  elpd_comp=elpd_comp,
  elpd_c1_c2= elpd_mix$elpd_c1_subject - elpd_mix$elpd_c2_subject,
  sub_ids=sub_ids
  )
#-------------------------
# Save
#-------------------------

saveRDS(output, file = output_file)
