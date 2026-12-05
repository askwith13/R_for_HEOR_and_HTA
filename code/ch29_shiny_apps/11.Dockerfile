# Extracted from ch29_shiny_apps.typ, lines 420-434
# Section: == 29.6 Deployment: shinyapps.io, Posit Connect, Docker, servers

# Illustrative only -- verify exact base image and package list for your setup
FROM rocker/shiny:4.3.2

# The quarto R package is only a wrapper: install the Quarto CLI in the image
# as well (see quarto.org/docs/get-started), or quarto_render() will fail.
RUN install2.r --error \
    shiny bslib ggplot2 dplyr quarto rsconnect RSQLite renv

COPY ./tb_model_app /srv/shiny-server/tb_model_app

EXPOSE 3838

CMD ["/usr/bin/shiny-server"]
