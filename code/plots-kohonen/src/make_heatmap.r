#!/usr/local/bin/R

args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 2) {
  stop("Usage: 
  Rscript script.R <som_file> <target_file>")
}

#-------------------------
# Read the args
#-------------------------
require(ggplot2)
require(reshape2)

som_file <- args[1]
target_file <- args[2]

som_objs <- readRDS(som_file)
# Convert matrix to long-format data frame
df <- melt(som_objs$som_model$data)


p <- ggplot(df, aes(x = Var2, y = Var1, fill = value)) +
  geom_tile(color = NA) +
  labs(x = "Sample", y = "Variable") +
  theme_minimal() +
  theme(
    axis.text.y = element_blank(),
    axis.text.x = element_blank(),
    panel.grid = element_blank()
    ) +
  scale_fill_gradient2(
    low = "#35978f",
    mid = "#f5f5f5",
    high = "#bf812d",
    midpoint = 0,
    name = "Value"
    )


ggsave(target_file, plot = p, width = 1.5, height = 8)  # inches
