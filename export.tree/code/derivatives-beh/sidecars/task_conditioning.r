require(jsonlite)

sidecar_list <- list(
  trial_id = list(
    Description = unbox("Indicates the order of trials in each condition."),
    Value = unbox("Integer")
  ),
  shock = list(
    Description = unbox("Indicates whether a shock was applied in the CS+ condition."),
    Levels = list(
        '1' = unbox("yes"),
        '0' = unbox("no")
    )
  ),
  response_csp = list(
    Description = unbox("Indicates shock expectancy in the CS+ condition."),
    Levels = list(
        '1' = unbox("Indicates that shock is expected."),
        '0' = unbox("Indicates that shock is not expected.")
    )
  ),
  response_csm = list(
    Description = unbox("Indicates shock expectancy in the CS- condition."),
    Levels = list(
        '1' = unbox("Indicates that shock is expected."),
        '0' = unbox("Indicates that shock is not expected.")
    )
  )
)

sidecar <- toJSON(sidecar_list, pretty = TRUE)


