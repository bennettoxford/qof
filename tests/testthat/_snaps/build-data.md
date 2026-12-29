# select_columns() uses the raw name available in each period

    Code
      select_columns(data, c(columns, optional_columns))
    Condition
      Error in `select_columns()`:
      ! No raw column found for "name"
      i Raw columns: "practicecode" and "other"

# get_labels() needs a label for every code

    Code
      get_labels(c("OB", "NEW"), labels)
    Condition
      Error in `get_labels()`:
      ! No label found for "NEW"

# check_tidy() stops if there are duplicate rows

    Code
      check_tidy(data[c(2, 2), ], "name")
    Condition
      Error in `check_tidy()`:
      ! Found 1 duplicate row

