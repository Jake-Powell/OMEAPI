# Helper to get and save OME API token

Provides instructions on how to obtain and store an API token for the
OME API. Users must complete this step before using any functionality
that requires authentication. Obtaining a token requires contacting the
OME team via email.

## Usage

``` r
cs_use_token()
```

## Details

After requesting access, you will be able to retrieve your API token
from DOME. Once retrieved, the token should be stored in your
`.Renviron` file under the name `OME_CS_TOKEN` and R must be restarted
for the change to take effect.

## Examples

``` r
if (FALSE) { # \dontrun{
# Display instructions to set up an OME API token
cs_use_token()
} # }
```
