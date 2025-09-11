require(jsonlite)

sidecar_list <- list(
  Name = unbox("Fitting reinforcement learning models to behavioural data from threat conditioning"),
  DatasetType = unbox("results"),
  License = unbox("CC-BY-4.0"),
  Authors = c("MASKED"),
  Acknowledgements = unbox("Special thanks to Dr. Felix Kalbe for sharing the original dataset."),
  GeneratedBy = list(
    Name = unbox("Custom code"),
    CodeURL = unbox("bids::code/results-rl/Makefile"),
    Container = unbox("bids::dockerfiles/r-stan")
  ),
  SourceDatasets = list(
    list(
      URL = unbox("bids::derivatives-beh"),
      Version = unbox("This dataset")
    )
  )
)

sidecar <- toJSON(sidecar_list, pretty = TRUE)


