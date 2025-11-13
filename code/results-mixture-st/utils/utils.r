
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

betas_m_mat <- do.call(rbind, obj$betas_m)
betas_ci_low_mat <- do.call(rbind, obj$betas_ci_low)
betas_ci_high_mat <- do.call(rbind, obj$betas_ci_high)

betas_m_mat[,1] <- qlogis(betas_m_mat[,1])
betas_ci_low_mat[,1] <- qlogis(betas_ci_low_mat[,1])
betas_ci_high_mat[,1] <- qlogis(betas_ci_high_mat[,1])

vec <- c(
  "phi",
  "beta[1]", "beta[2]", "beta[3]", "beta[4]",
  "beta[5]", "beta[6]", "beta[1]", "beta[2]",
  "beta[3]", "beta[4]", "beta[5]", "beta[6]"
)
pdf("0000.pdf")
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
ylim_all <- range(low_all, high_all)

# ---- Plot ----
plot(
  x_all, mean_all,
  ylim = ylim_all,
  xaxt = "n",
  xlab = "Parameter",
  ylab = "Estimate",
  pch  = c(rep(0, 3), rep(19, 6*3), rep(21, 6*3))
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
  las = 2     # ← vertical labels
)
abline(h=0, lty=2)
abline(h=0.18, lty=3)
abline(h=-0.18, lty=3)

legend(
  "topright",
  legend = c("gr1", "gr2"),
  pch    = c(19,21),
  bty    = "n"
)

dev.off()

for (j in 1:13){
  print(vec[j])
foo <- (
posterior_overlap(obj$betas[[1]][,j], obj$betas[[2]][,j]) +
posterior_overlap(obj$betas[[1]][,j], obj$betas[[3]][,j]) +
posterior_overlap(obj$betas[[3]][,j], obj$betas[[2]][,j])
) / 3
print(foo)
}

# [1] "phi"
# [1] 0.7650283
# [1] "beta[1]"
# [1] 0.5759476
# [1] "beta[2]"
# [1] 0.4778328
# [1] "beta[3]"
# [1] 0.7961219
# [1] "beta[4]"
# [1] 0.712556
# [1] "beta[5]"
# [1] 0.7133376
# [1] "beta[6]"
# [1] 0.6199039
# [1] "beta[1]"
# [1] 0.5010086
# [1] "beta[2]"
# [1] 0.5454572
# [1] "beta[3]"
# [1] 0.7332582
# [1] "beta[4]"
# [1] 0.533286
# [1] "beta[5]"
# [1] 0.4679509
# [1] "beta[6]"
# [1] 0.6689667