args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 4) {
  stop("Usage: 
  Rscript script.R  <tsv>
                    <stanfit>
                    <standata>
                    <output_file>"
  )
}


#-------------------------
# Read the args
#-------------------------

tsv_file <- args[1]
stanfit_file <- args[2]
data_file <- args[3]
target_file <- args[4]

#-------------------------
# Load 
#-------------------------
require(dplyr)
require(readr)

data_tsv <- read_tsv(tsv_file)
stanfit <- readRDS(stanfit_file)
samples <- as.matrix(stanfit)
rm(stanfit)
parnames <- colnames(samples)

data <- readRDS(data_file)
Xc <- data[['data_list']][['X_design_olditems']][1:6, 1:6]

#-------------------------
# rho 
#-------------------------

matching_parnames <- parnames[grep(paste("p_z", collapse = "|"), parnames)]
p_z <- colMeans(samples[, matching_parnames])

matching_parnames <- parnames[grep(paste("z_u_beta_rho", collapse = "|"), parnames)]
vect <- colMeans(samples[, matching_parnames])

z_u_beta_rho <- matrix(vect, nrow = 285, ncol = 6, byrow = T)
beta_rho1 <- colMeans(samples[, matching_parnames <- parnames[grep(paste("beta_rho1", collapse = "|"), parnames)]])
beta_rho2 <- colMeans(samples[, matching_parnames <- parnames[grep(paste("beta_rho2", collapse = "|"), parnames)]])

u_beta_rho <- matrix(NA, nrow = 285, ncol = 6, byrow = T)

for (i in 1:285){
    if (p_z[i] > .5) {
        u_beta_rho[i, ] <- z_u_beta_rho[i,] + beta_rho1
    } else {
        u_beta_rho[i, ] <- z_u_beta_rho[i,] + beta_rho2
    }
}

rho <- Xc %*% t(u_beta_rho[,1:6]) # 6 by S
rho <- t(rho)

rho_ <- matrix(NA, ncol=6, nrow=285)
rho_[,1] <- rowMeans(rho)
rho_[,2] <- rowMeans(rho[,c(2,5)]) - rowMeans(rho[,c(1,4)])
rho_[,3] <- rowMeans(rho[,c(3,6)]) - rowMeans(rho[,c(2,5)])
rho_[,4] <- rho[,4] - rho[,1]
rho_[,5] <- rho[,5] - rho[,2]
rho_[,6] <- rho[,6] - rho[,3]

#-------------------------
# CR 
#-------------------------

data_tsv_sorted <- data_tsv %>% arrange(study_id, id)

df_tsv_sorted <- data_tsv_sorted %>% 
  select(
    CSm_pre_conditioning, 
    CSm_conditioning, 
    CSm_post_conditioning, 
    CSp_pre_conditioning, 
    CSp_conditioning, 
    CSp_post_conditioning, 
    CSm_fa, 
    CSp_fa
  )

cr_mat <- as.matrix(df_tsv_sorted)
CR_MAT_CSm <- cr_mat[,1:3] - cr_mat[,7]
CR_MAT_CSp <- cr_mat[,4:6] - cr_mat[,8]
CR <- cbind(CR_MAT_CSp, CR_MAT_CSm)

# compute distribution of phase differences

CR_ <- matrix(NA, ncol=6, nrow=285)
CR_[,1] <- rowMeans(CR)
CR_[,2] <- rowMeans(CR[,c(2,5)]) - rowMeans(CR[,c(1,4)])
CR_[,3] <- rowMeans(CR[,c(3,6)]) - rowMeans(CR[,c(2,5)])
CR_[,4] <- CR[,4] - CR[,1]
CR_[,5] <- CR[,5] - CR[,2]
CR_[,6] <- CR[,6] - CR[,3]

pdf(target_file)

labels = c("phase 2 vs. phase 1", "phase 3 vs. phase 2")
for (i in 2:3){
    plot(
      density(CR_[,i], bw="SJ"),
      xlab = paste(labels[i-1], "(CR)"),
      main = ""
    )

    plot(
      density(plogis(rho_[,i]), bw="SJ"),
      xlab = bquote(.(labels[i-1]) ~ "(" * rho * ")"),
      main = ""
    )

    # plot(
    #   density(u_beta_rho[,i], bw="SJ"),
    #   main = parse(text = paste0("beta[", i, "]"))
    # )
}
dev.off()
