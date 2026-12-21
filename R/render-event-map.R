#' Colors used for the markers on the Bioinformatics Day map
event_map_colors <- c(
    venue = "#1a81c2",
    train = "#8aca25",
    bus = "#e0a020"
)

#' Renders a map with the conference venue and travel connections.
#'
#' @param places Data frame with one row per place and the columns `label`,
#'   `type`, `lat`, and `lon`. `type` is one of `venue`, `train`, or `bus`.
#' @param height Height of the Leaflet widget in pixels.
#'
#' @return A Leaflet HTML widget.
render_event_map <- function(places, height = 450) {
    places$color <- unname(event_map_colors[places$type])
    venue <- places[places$type == "venue", ]

    leaflet::leaflet(
        data = places,
        width = "100%",
        height = height,
        options = leaflet::leafletOptions(
            scrollWheelZoom = TRUE,
            zoomSnap = 0.25
        )
    ) |>
        leaflet::addProviderTiles("OpenStreetMap.Mapnik") |>
        leaflet::addCircleMarkers(
            data = venue,
            lng = ~lon,
            lat = ~lat,
            radius = 24,
            stroke = FALSE,
            fillColor = ~color,
            fillOpacity = 0.2,
            options = leaflet::pathOptions(interactive = FALSE)
        ) |>
        leaflet::addCircleMarkers(
            data = places,
            lng = ~lon,
            lat = ~lat,
            radius = 9,
            stroke = TRUE,
            color = "#ffffff",
            weight = 2,
            fillColor = ~color,
            fillOpacity = 1,
            label = ~label,
            labelOptions = leaflet::labelOptions(
                noHide = TRUE,
                direction = "top",
                textOnly = TRUE,
                offset = c(0, -10),
                style = list(
                    "font-size" = "12px",
                    "font-weight" = "600",
                    "color" = "#1a365d",
                    "background-color" = "rgba(255, 255, 255, 0.85)",
                    "padding" = "3px 6px",
                    "border-radius" = "4px"
                )
            )
        ) |>
        leaflet::addScaleBar(position = "bottomleft") |>
        leaflet::fitBounds(
            lng1 = min(places$lon),
            lat1 = min(places$lat),
            lng2 = max(places$lon),
            lat2 = max(places$lat),
            options = list(padding = c(50, 50))
        )
}
