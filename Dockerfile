# use R as base environment
FROM rocker/r-ver:4.4.2

# install system dependencies
RUN apt-get update -qq && apt-get install -y --no-install-recommends \
    libssl-dev \
    libcurl4-openssl-dev \
    libsodium-dev \
    libpng-dev \
    libxml2-dev \
    pandoc \
    && rm -rf /var/lib/apt/lists/*

# install required R packages
RUN R -e "options(warn = 2); install.packages(c('plumber', 'tidymodels', 'ranger', 'readxl', 'dplyr'))"

# copy API & data into  container
COPY api.R api.R
COPY data data

# make port 8000 available
EXPOSE 8000

# start the plumber API
ENTRYPOINT ["Rscript", "-e", "pr <- plumber::plumb('api.R'); pr$run(host='0.0.0.0', port=8000)"]
