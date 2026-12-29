# unknown datasets and versions give a clear error

    Code
      qof_versions("unknown")
    Condition
      Error in `qof_versions()`:
      ! `dataset` must be one of "prevalence", "achievement", or "geography", not "unknown".
    Code
      get_prevalence(version = "0.0.0")
    Condition
      Error in `get_prevalence()`:
      ! Version "0.0.0" is not available for "prevalence"
      i Available versions: "0.2.0" and "0.1.0"
    Code
      get_prevalence(version = c("0.1.0", "0.2.0"))
    Condition
      Error in `get_prevalence()`:
      ! `version` must be a single string

