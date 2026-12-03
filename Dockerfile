# use R plumber as base environment
FROM rstudio/plumber

# install system dependencies
RUN apt-get update -qq && apt-get install -y \
    libssl-dev \
    libcurl4-gnutls-dev \
    libpng-dev \
    pandoc

# install required R packages
RUN R -e "install.packages(c('tidymodels', 'ranger', 'readxl', 'dplyr', 'plumber'))"

# copy API & data into  container
COPY api.R api.R
COPY data data

# make port 8000 available
EXPOSE 8000

# start the plumber API
ENTRYPOINT ["R", "-e", "pr <- plumber::plumb('api.R'); pr$run(host='0.0.0.0', port=8000)"]
