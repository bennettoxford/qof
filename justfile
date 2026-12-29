set positional-arguments := true

alias help := list

# List available commands
list:
    @just --list --unsorted

# Format R code using air
fix:
    air format .

# Regenerate documentation from the comments in the R code
document:
    Rscript --quiet --vanilla -e 'devtools::document()'

# Build and install package
build:
    Rscript --quiet --vanilla -e 'pak::local_install()'

# Run fast, network-free tests
test:
    Rscript --quiet --vanilla -e 'devtools::test()'

# Run R's full package health check
check:
    Rscript --quiet --vanilla -e 'devtools::check()'

# Render README.Rmd to README.md
render-readme:
    Rscript --quiet --vanilla -e 'devtools::load_all(quiet = TRUE); rmarkdown::render("README.Rmd", output_format = rmarkdown::github_document(html_preview = FALSE), output_file = "README.md", clean = TRUE)'

# Build pkgdown site
docs-build:
    Rscript --quiet --vanilla -e 'pkgdown::build_site()'

# Preview pkgdown site in a browser
docs-serve:
    Rscript --quiet --vanilla -e 'servr::httw("docs", initpath = "index.html", browser = TRUE)'

# Build and preview pkgdown site
docs: docs-build docs-serve

# Rebuild all datasets from the raw NHS England files
build-data:
    Rscript --quiet --vanilla data-raw/prevalence.R
    Rscript --quiet --vanilla data-raw/achievement.R
    Rscript --quiet --vanilla data-raw/geography.R

# Update the raw column names in inst/schemas/
update-schemas:
    Rscript --quiet --vanilla data-raw/schemas.R

# Usage: just release <dataset> <version> [notes]
# Example: just release prevalence 0.2.0 "QOF prevalence 2013-14 to 2025-26"
# Publish one dataset to GitHub as a new release (push your branch first)
release dataset version notes='':
    #!/usr/bin/env bash
    set -euo pipefail
    tag="${1//_/-}-v$2"
    gh release create "$tag" "data-raw/$1.parquet" --title "$tag" --notes "$3" --target "$(git branch --show-current)"
