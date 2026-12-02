#' Formats a webinar's date, time, and timezone.
#'
#' @param date Date in ISO format (YYYY-MM-DD).
#' @param time Time in 24-hour format (HH:MM).
#' @param tz Timezone name.
#'
#' @return Formatted date and time.
format_datetime <- function(date, time, tz = "Europe/Helsinki") {
    dt <- as.POSIXct(
        paste(date, time),
        format = "%Y-%m-%d %H:%M",
        tz = tz
    )

    label <- paste0(
        format(dt, "%-d %B %Y, %A, %H:%M %Z", tz = tz),
        " (",
        tz,
        ")"
    )
}

#' Creates a markdown link when the URL is available.
#'
#' @param text Text to display.
#' @param url Optional URL. When NULL or empty, the text is returned as is.
#'
#' @return Text, optionally formatted as a Markdown link.
md_link <- function(text, url = NULL) {
    if (is.null(url) || length(url) == 0 || is.na(url) || !nzchar(url)) {
        return(text)
    }

    sprintf("[%s](%s)", text, url)
}

#' Renders events (BioBeers, BioWebinars, and other events) from a YAML file.
#'
#' Webinar entries may optionally include `speaker_url` (ex. speaker website or
#' LinkedIn) and `topic_url`.
#'
#' @param path Path to yaml file with events.
#' @param type Type of event (biobeers, webinars, or other).
#'
#' @return Character vector of events separated by a new line.
render_events <- function(path, type) {
    # Read yaml file with the correct t ype
    items <- yaml::read_yaml(path)[[type]]

    # Create lines to render
    lines <- vapply(
        items,
        function(item) {
            if (type == "webinars") {
                date_time <- format_calendar_datetime(
                    item$date,
                    item$time,
                    item$timezone
                )

                fields <- c(
                    sprintf(
                        "**Speaker**: %s",
                        md_link(item$speaker, item$speaker_url)
                    ),
                    sprintf("**Affiliation**: %s", item$affiliation),
                    sprintf(
                        "**Topic**: %s",
                        md_link(item$topic, item$topic_url)
                    ),
                    sprintf("**Date:** %s", date_time$date),
                    sprintf("**Time:** %s", date_time$time)
                )

                paste(fields, collapse = "\n\n")
            } else {
                label <- if (identical(type, "other")) item$name else item$city

                if (!is.null(item$status)) {
                    return(sprintf("**%s:** %s", label, item$status))
                }

                date <- format(as.Date(item$date), "%-d %B %Y")
                weekday <- format(as.Date(item$date), "%A")

                if (identical(type, "other")) {
                    paste(
                        sprintf("**%s**", label),
                        sprintf("**Date:** %s, %s", date, weekday),
                        sprintf("**Time:** %s", item$time),
                        sprintf("**Location:** %s", item$place),
                        sep = "\n\n"
                    )
                } else {
                    details <- paste(
                        paste(date, weekday, sep = ", "),
                        paste(item$time, sprintf("@ %s", item$place)),
                        sep = "<br>"
                    )

                    sprintf("**%s:** %s", label, details)
                }
            }
        },
        character(1)
    )
    paste(lines, collapse = "\n\n")
}

#' Escapes text for safe use in HTML.
#'
#' @param text Text to escape.
#'
#' @return Escaped text.
calendar_escape <- function(text) {
    text <- as.character(text)
    text <- gsub("&", "&amp;", text, fixed = TRUE)
    text <- gsub("<", "&lt;", text, fixed = TRUE)
    text <- gsub(">", "&gt;", text, fixed = TRUE)
    text <- gsub('"', "&quot;", text, fixed = TRUE)
    gsub("'", "&#39;", text, fixed = TRUE)
}

#' Converts an optional event field to text.
#'
#' @param value Field value.
#'
#' @return Character string, or an empty string when the field is missing.
calendar_text <- function(value) {
    if (is.null(value) || length(value) == 0) {
        return("")
    }

    value <- as.character(value)
    value <- value[!is.na(value) & nzchar(value)]
    paste(value, collapse = " ")
}

#' Renders other events as rows with optional event-specific images.
#'
#' The events page already has two fixed panels (BioBeers and BioWebinars), so
#' only two additional rows are shown to keep the page at four panels maximum.
#'
#' @param path Path to yaml file with events.
#' @param max_events Maximum number of other events to show.
#'
#' @return Markdown rows for the events page.
render_other_events <- function(path, max_events = 2) {
    items <- yaml::read_yaml(path)[["other"]]

    if (is.null(items) || length(items) == 0 || max_events < 1) {
        return("")
    }

    if (is.finite(max_events) && length(items) > max_events) {
        items <- items[seq_len(max_events)]
    }

    rows <- vapply(
        items,
        function(item) {
            name <- calendar_text(item$name)
            if (!nzchar(name)) {
                name <- "Other event"
            }

            if (!is.null(item$status)) {
                details <- sprintf("**Status:** %s", calendar_text(item$status))
            } else {
                date <- format(as.Date(item$date), "%-d %B %Y")
                weekday <- format(as.Date(item$date), "%A")

                details <- paste(
                    sprintf("**Date:** %s, %s", date, weekday),
                    sprintf("**Time:** %s", calendar_text(item$time)),
                    sprintf("**Location:** %s", calendar_text(item$place)),
                    sep = "\n\n"
                )
            }

            registration_url <- calendar_text(item$url)
            if (nzchar(registration_url)) {
                details <- paste0(
                    details,
                    "\n\n[Register](",
                    registration_url,
                    "){.btn .btn-dark .rounded-pill target=\"_blank\"}"
                )
            }

            image <- calendar_text(item$image)
            if (nzchar(image)) {
                if (!grepl("^https?://", image)) {
                    image <- paste0("../", image)
                }

                paste0(
                    ":::: {.g-col-12 .g-col-md-6 .text-center .mt-4}\n\n",
                    sprintf("![](%s){.img-fluid}\n\n", image),
                    "::::\n\n",
                    ":::: {.g-col-12 .g-col-md-6 .mt-4}\n\n",
                    sprintf("## %s {.mt-0}\n\n", name),
                    details,
                    "\n\n::::"
                )
            } else {
                paste0(
                    ":::: {.g-col-12 .mt-4}\n\n",
                    sprintf("## %s {.mt-0}\n\n", name),
                    details,
                    "\n\n::::"
                )
            }
        },
        character(1)
    )

    paste(rows, collapse = "\n\n")
}

#' Formats a webinar's date and time for separate calendar lines.
#'
#' @param date Date in ISO format (YYYY-MM-DD).
#' @param time Time in 24-hour format (HH:MM).
#' @param tz Timezone name.
#'
#' @return List with `date` and `time` labels.
format_calendar_datetime <- function(date, time, tz = "Europe/Helsinki") {
    if (is.null(tz) || !nzchar(tz)) {
        tz <- "Europe/Helsinki"
    }

    dt <- as.POSIXct(
        paste(date, time),
        format = "%Y-%m-%d %H:%M",
        tz = tz
    )

    list(
        date = format(dt, "%A, %-d %B %Y", tz = tz),
        time = paste0(format(dt, "%H:%M %Z", tz = tz), " (", tz, ")")
    )
}

#' Joins and escapes the metadata shown for one calendar event.
#'
#' @param parts Metadata fields.
#'
#' @return Escaped metadata separated by line breaks.
calendar_meta <- function(parts) {
    parts <- vapply(parts, calendar_text, character(1))
    parts <- parts[nzchar(parts)]
    paste(calendar_escape(parts), collapse = "<br>")
}

#' Renders one event as an item in the index page calendar.
#'
#' @param entry Event entry created by `render_event_calendar()`.
#'
#' @return HTML for one calendar item.
render_calendar_item <- function(entry) {
    item <- entry$item
    date <- entry$date
    is_webinar <- identical(entry$type, "webinars")

    if (is_webinar) {
        type_label <- "BioWebinar"
        href <- "pages/bioinformatics-webinars.html"
        title <- calendar_text(item$topic)

        if (!nzchar(title)) {
            title <- "BioWebinar"
        }

        timezone <- calendar_text(item$timezone)
        if (!nzchar(timezone)) {
            timezone <- "Europe/Helsinki"
        }

        date_time <- format_calendar_datetime(
            item$date,
            item$time,
            timezone
        )

        meta <- calendar_meta(list(
            item$speaker,
            date_time$date,
            date_time$time
        ))
    } else {
        if (identical(entry$type, "other")) {
            type_label <- "Other"
            href <- "pages/events.html"

            title <- calendar_text(item$name)
            if (!nzchar(title)) {
                title <- "Other event"
            }
        } else {
            type_label <- "BioBeer"
            href <- "pages/events.html"
            title <- sprintf("BioBeer in %s", calendar_text(item$city))
        }

        meta <- calendar_meta(list(
            format(date, "%A, %-d %B %Y"),
            item$time,
            item$place
        ))
    }

    sprintf(
        paste0(
            '<li class="event-calendar-item">',
            '<a class="event-calendar-link" href="%s" title="%s">',
            '<span class="event-calendar-date" aria-hidden="true">',
            '<span class="event-calendar-day">%s</span>',
            '<span class="event-calendar-month">%s</span>',
            '</span>',
            '<span class="event-calendar-details">',
            '<span class="event-calendar-type">%s</span>',
            '<span class="event-calendar-title">%s</span>',
            '<span class="event-calendar-meta">%s</span>',
            '</span>',
            '</a>',
            '</li>'
        ),
        href,
        calendar_escape(title),
        format(date, "%d"),
        format(date, "%b"),
        type_label,
        calendar_escape(title),
        meta
    )
}

#' Renders upcoming events from a YAML file as a compact calendar list.
#'
#' Past events are skipped. BioBeer and Other entries with a non-null `status`
#' are also skipped because they do not have a confirmed date yet.
#'
#' @param path Path to yaml file with events.
#' @param n Maximum number of events to show.
#'
#' @return HTML for the event calendar, or an empty string if there are no
#'   events.
render_event_calendar <- function(path, n = 4) {
    event_data <- yaml::read_yaml(path)
    entries <- list()

    add_entries <- function(items, type) {
        for (item in items) {
            if (!identical(type, "webinars") && !is.null(item$status)) {
                next
            }

            if (is.null(item$date)) {
                next
            }

            date <- as.Date(item$date)
            if (length(date) != 1 || is.na(date) || date < Sys.Date()) {
                next
            }

            entries[[length(entries) + 1L]] <<- list(
                date = date,
                type = type,
                item = item
            )
        }
    }

    add_entries(event_data$biobeers, "biobeers")
    add_entries(event_data$webinars, "webinars")
    add_entries(event_data$other, "other")

    if (length(entries) == 0 || n < 1) {
        return("")
    }

    dates <- vapply(entries, function(entry) as.numeric(entry$date), numeric(1))
    entries <- entries[order(dates)]

    if (is.finite(n) && length(entries) > n) {
        entries <- entries[seq_len(n)]
    }

    items <- vapply(entries, render_calendar_item, character(1))

    paste0(
        '<section class="event-calendar" aria-labelledby="event-calendar-title">',
        '<div class="event-calendar-header">',
        '<h2 id="event-calendar-title">Upcoming events</h2>',
        '<a class="event-calendar-all" href="pages/events.html">View all events</a>',
        '</div>',
        '<ul class="event-calendar-list">',
        paste(items, collapse = "\n"),
        '</ul>',
        '</section>'
    )
}
