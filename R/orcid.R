#' Normalises an ORCID iD or profile URL to the canonical hyphenated form.
#'
#' @param value ORCID iD or profile URL.
#'
#' @return Canonical ORCID iD, or an empty or missing value unchanged.
normalise_orcid <- function(value) {
    if (length(value) == 0) {
        return(value)
    }

    value <- trimws(value)
    value <- sub(
        "^(https?://)?(www\\.)?orcid\\.org/",
        "",
        value,
        ignore.case = TRUE
    )
    id <- toupper(gsub("[[:space:]]", "", sub("/$", "", value)))

    # Also accept an iD without hyphens
    needs_hyphens <- !is.na(id) & grepl("^[0-9]{15}[0-9X]$", id)
    id[needs_hyphens] <- paste(
        substr(id[needs_hyphens], 1, 4),
        substr(id[needs_hyphens], 5, 8),
        substr(id[needs_hyphens], 9, 12),
        substr(id[needs_hyphens], 13, 16),
        sep = "-"
    )

    id
}

#' Builds the canonical ORCID profile URL for an iD or profile URL.
#'
#' @param value ORCID iD or profile URL.
#'
#' @return ORCID profile URL, or an empty or missing value unchanged.
orcid_profile_url <- function(value) {
    id <- normalise_orcid(value)
    url <- paste0("https://orcid.org/", id)
    empty <- is.na(id) | id == ""
    url[empty] <- id[empty]

    url
}

#' Returns the ORCID logo as a Bootstrap-style inline SVG icon.
#'
#' @return HTML string containing an SVG icon.
orcid_icon <- function() {
    paste0(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" ',
        'width="1.25em" height="1.25em" fill="currentColor" ',
        'class="bi bi-orcid fs-5" aria-hidden="true">',
        '<path d="M12 0C5.372 0 0 5.372 0 12s5.372 12 12 12 12-5.372 12-12S18.628 0 12 0z',
        'M7.369 4.378c.525 0 .947.431.947.947s-.422.947-.947.947a.95.95 0 0 1-.947-.947c0-.525.422-.947.947-.947z',
        'm-.722 3.038h1.444v10.041H6.647V7.416z',
        'm3.562 0h3.9c3.712 0 5.344 2.653 5.344 5.025 0 2.578-2.016 5.025-5.325 5.025h-3.919V7.416z',
        'm1.444 1.303v7.444h2.297c3.272 0 4.022-2.484 4.022-3.722 0-2.016-1.284-3.722-4.097-3.722h-2.222z"/></svg>'
    )
}
