# GP practices and regions

## Dataset description

The geography data links each GP practice code in the Quality and
Outcomes Framework (QOF) to its NHS region. The prevalence and
achievement data are at GP practice level and do not include regions.
Join the geography data by `reporting_period` and `practice_code` to
summarise the data by region.

| Column             | Description                                            |
|:-------------------|:-------------------------------------------------------|
| `reporting_period` | NHS financial year (e.g., `2024-25`)                   |
| `start_date`       | Start date of the reporting period                     |
| `end_date`         | End date of the reporting period                       |
| `practice_code`    | GP practice code                                       |
| `practice_name`    | GP practice name                                       |
| `region_ods_code`  | Organisation Data Service (ODS) code of the NHS region |
| `region_name`      | Name of the NHS region                                 |

Table 1: Columns in the geography dataset.

``` r

library(qof)
library(dplyr)

df_geography <- get_geography(version = "0.1.0")

df_geography
#> # A tibble: 89,423 × 7
#>    reporting_period start_date end_date   practice_code practice_name           
#>    <chr>            <date>     <date>     <chr>         <chr>                   
#>  1 2025-26          2025-04-01 2026-03-31 A81005        SPRINGWOOD SURGERY      
#>  2 2025-26          2025-04-01 2026-03-31 A81009        VILLAGE MEDICAL CENTRE  
#>  3 2025-26          2025-04-01 2026-03-31 A81012        WESTBOURNE MEDICAL CENT…
#>  4 2025-26          2025-04-01 2026-03-31 A81013        BROTTON SURGERY         
#>  5 2025-26          2025-04-01 2026-03-31 A81017        WOODBRIDGE PRACTICE     
#>  6 2025-26          2025-04-01 2026-03-31 A81020        MARTONSIDE MEDICAL CENT…
#>  7 2025-26          2025-04-01 2026-03-31 A81021        NORMANBY MEDICAL CENTRE 
#>  8 2025-26          2025-04-01 2026-03-31 A81023        THE ENDEAVOUR PRACTICE  
#>  9 2025-26          2025-04-01 2026-03-31 A81036        NORTON MEDICAL CENTRE   
#> 10 2025-26          2025-04-01 2026-03-31 A81037        THE ERIMUS PRACTICE     
#> # ℹ 89,413 more rows
#> # ℹ 2 more variables: region_ods_code <chr>, region_name <chr>
```

## Region names

Region names are written differently across reporting periods, so use
`region_ods_code` to group practices:

``` r

df_geography |>
  filter(region_ods_code == "Y62") |>
  distinct(reporting_period, region_name)
#> # A tibble: 8 × 2
#>   reporting_period region_name                    
#>   <chr>            <chr>                          
#> 1 2025-26          NORTH WEST COMMISSIONING REGION
#> 2 2024-25          North West                     
#> 3 2023-24          North West                     
#> 4 2022-23          North West                     
#> 5 2021-22          North West                     
#> 6 2020-21          North West                     
#> 7 2019-20          North West                     
#> 8 2018-19          North West
```

See [Calculate prevalence by
region](https://bennettoxford.github.io/qof/articles/prevalence-by-region.md)
for a worked example.

## Notes

- The seven regions used in 2025-26 are available from 2018-19. Earlier
  reporting periods also have larger regions, for example `Y54` for the
  North of England.
- NHS England maps GP practices to regions using [reference
  data](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex#gp-practice-mappings)
  from 1 April in the year of publication.

## Resources

- [QOF
  publications](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data)
  with the reports and raw data for each reporting period
- [Technical annex
  2025-26](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/technical-annex)
  with definitions of the registers, list sizes, and measures
- [Data quality annex
  2025-26](https://digital.nhs.uk/data-and-information/publications/statistical/quality-and-outcomes-framework-achievement-prevalence-and-exceptions-data/2025-26/data-quality-annex)
  with changes to the indicators in each reporting period
- [Business
  rules](https://digital.nhs.uk/data-and-information/data-collections-and-data-sets/data-collections/quality-and-outcomes-framework-qof/business-rules)
  with the rules behind each register and indicator
- [QOF guidance
  2025/26](https://www.england.nhs.uk/wp-content/uploads/2025/03/quality-outcomes-framework-guidance-for-2025-26.pdf)
  with the rationale for each indicator
