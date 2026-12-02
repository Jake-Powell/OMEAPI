
<!-- README.md is generated from README.Rmd. Please edit that file -->

# OMEAPI <a href="https://jake-powell.github.io/OMEAPI/"><img src="man/figures/logo.png" align="right" height="139" alt="OMEAPI website" /></a>

<!-- badges: start -->

<!-- badges: end -->

The OMEAPI package provides a way to access data held within the Data
Platform for the Observatory for Mathematical Education (DOME) directly
from R.

The package communicates with DOME through its Application Programming
Interface (API), allowing users to retrieve data without needing to
manually export it from the platform or construct API requests
themselves.

The package covers all DOME API endpoints, with functions to retrieve
information on schools, classes, students, teachers, parents, surveys
and survey responses, as well as other information held within DOME.
Data are returned as data frames for further processing and analysis
within R.

To use the package, you will need an API token which provides
authenticated access to DOME. For information on obtaining an API token,
please contact <mathsobservatory@nottingham.ac.uk>.

# Installation

The package can be installed directly from GitHub using:

``` r
remotes::install_github("Jake-Powell/OMEAPI")
```

# Getting started

Before querying data from DOME, you will need to configure your API
token using `cs_use_token()`.

``` r
library(OMEAPI)

cs_use_token()
```

Once configured, you can start retrieving data from DOME without needing
to supply your token each time.

``` r
# Get all schools
schools = cs_schools()

# Get all surveys
surveys = cs_surveys()

# Get responses for a particular survey
survey_responses = cs_surveys_responses(
  id = surveys$id[1]
)
```

# Further information

For further information on using the package, including examples and
documentation for each function, please see the [OMEAPI
website](https://jake-powell.github.io/OMEAPI/).

The [Getting started
guide](https://jake-powell.github.io/OMEAPI/articles/How-to-use-OMEAPI.html)
provides a more detailed introduction to using the package to retrieve
data from DOME.
