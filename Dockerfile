FROM rocker/shiny:4.4.1

RUN R -e "install.packages(c('DT','readxl','writexl'), repos='https://cloud.r-project.org')"

WORKDIR /app
COPY . /app

EXPOSE 10000
CMD ["R", "-e", "shiny::runApp('/app', host='0.0.0.0', port=as.numeric(Sys.getenv('PORT', '10000')))"]
