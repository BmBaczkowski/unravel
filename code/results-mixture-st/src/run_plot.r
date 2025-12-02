args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 2) {
  stop("Usage: 
  Rscript script.R  <pars>
                    <output_file>"
  )
}


#-------------------------
# Read the args
#-------------------------

pars_file <- args[1]
target_file <- args[2]

#-------------------------
# Load 
#-------------------------

pars <- readRDS(pars_file)


betas_m_mat <- do.call(rbind, pars$betas_m)
betas_ci_low_mat <- do.call(rbind, pars$betas_ci_low)
betas_ci_high_mat <- do.call(rbind, pars$betas_ci_high)

# transform phi probability to logit space
betas_m_mat[,1] <- qlogis(betas_m_mat[,1])
betas_ci_low_mat[,1] <- qlogis(betas_ci_low_mat[,1])
betas_ci_high_mat[,1] <- qlogis(betas_ci_high_mat[,1])

#-------------------------
# Util function 
#-------------------------

posterior_overlap <- function(samples1, samples2, n_grid = 1000) {
  # Estimate densities
  d1 <- density(samples1, n = n_grid)
  d2 <- density(samples2, n = n_grid)
  
  # Interpolate to common grid
  x <- seq(max(min(d1$x), min(d2$x)),
           min(max(d1$x), max(d2$x)),
           length.out = n_grid)
  
  p1 <- approx(d1$x, d1$y, xout = x)$y
  p2 <- approx(d2$x, d2$y, xout = x)$y
  
  # Compute overlap
  overlap <- sum(pmin(p1, p2)) * (x[2] - x[1])
  return(overlap)
}

#-------------------------
# Plot 
#-------------------------

vec <- parse(text = c(
  "phi",
  "beta[1]", "beta[2]", "beta[3]", "beta[4]",
  "beta[5]", "beta[6]", "beta[1]", "beta[2]",
  "beta[3]", "beta[4]", "beta[5]", "beta[6]"
))


pdf(target_file)

# Number of groups (rows i) and parameters (columns j)
ng <- nrow(betas_m_mat)       # should be 3 for "groups by 3"
np <- ncol(betas_m_mat)

# Base x positions: one per parameter j
x_base <- 1:np

# Small horizontal offsets so the 3 groups don't sit on top of each other
offsets <- seq(-0.2, 0.2, length.out = ng)  # one offset per row (i)

# Build full x positions for all (i, j)
x_all <- as.vector(outer(offsets, x_base, `+`))  # length = ng * np

# Vectorize matrices (column-major)
mean_all   <- as.vector(betas_m_mat)
low_all    <- as.vector(betas_ci_low_mat)
high_all   <- as.vector(betas_ci_high_mat)

# Common y-limits over ALL values
ylim_all <- range(low_all, high_all + .5)

# ---- Plot ----
plot(
  x_all, mean_all,
  ylim = ylim_all,
  xaxt = "n",
  xlab = "Parameter",
  ylab = "Estimate (log-odds)",
  pch  = c(rep(0, 3), rep(19, 6*3), rep(21, 6*3)),
  bty = 'l'
)

arrows(
  x0 = x_all,
  y0 = low_all,
  x1 = x_all,
  y1 = high_all,
  angle = 90,
  code  = 3,
  length = 0.03
)

# X-axis: one tick per parameter / column
# axis(1, at = x_base, labels = colnames(betas_m_mat))
axis(
  1,
  at = x_base,
  labels = vec,
  las = 1
)
abline(h=0, lty=2)
# abline(h=0.18, lty=3)
# abline(h=-0.18, lty=3)

legend(
  "topright",
  legend = c("Subgroup 1", "Subgroup 2"),
  pch    = c(19,21),
  bty    = "n"
)



## ---- 1) Compute average posterior overlap per parameter j ----
overlap_vec <- numeric(np)

for (j in 1:np) {
  overlap_vec[j] <- (
    posterior_overlap(pars$betas[[1]][, j], pars$betas[[2]][, j]) +
    posterior_overlap(pars$betas[[1]][, j], pars$betas[[3]][, j]) +
    posterior_overlap(pars$betas[[2]][, j], pars$betas[[3]][, j])
  ) / 3
}

## ---- 2) Find y-position above each group of 3 points ----
# For each parameter j, find the maximum CI upper bound among its groups
y_top_by_param <- sapply(1:np, function(j) {
  idx <- ((j - 1) * ng + 1):(j * ng)   # indices in high_all for parameter j
  max(high_all[idx])
})

# Add a small vertical offset so text is above the error bars
y_text <- y_top_by_param + 0.05 * diff(ylim_all)

## ---- 3) Add text (overlap) above each parameter group ----
text(
  x = x_base,
  y = y_text,
  # labels = sprintf("%.2f", overlap_vec),  # format to 2 decimals
  labels = parse(text = paste0("kappa==", sprintf("%.2f", overlap_vec))),
  cex = 0.7
)

dev.off()
