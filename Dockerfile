# Author: Roberto Olvera Hernandez
# Date: 2025-09-30

# Start from a specific R version base image
FROM rocker/verse:4.3.1

# Install system dependencies (e.g., for 'sf', 'curl', 'xml2' packages)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    libudunits2-dev \
    libgdal-dev \
    libgeos-dev \
    libproj-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev && \
    rm -rf /var/lib/apt/lists/*

# Install PLINK1.9
RUN mkdir /tmp/plink && \
    cd /tmp/plink && \
    wget -q https://s3.amazonaws.com/plink1-assets/plink_linux_x86_64_20250819.zip && \
    unzip plink_linux_x86_64_20250819.zip && \
    cp plink /usr/local/bin/ && \
    chmod 755 /usr/local/bin/plink && \
    rm -rf /tmp/plink

WORKDIR /tmp/

# Copy the list of R packages to install first (for better caching)
COPY renv.lock renv.lock
COPY .Rprofile .Rprofile
COPY renv/activate.R renv/activate.R
COPY renv/settings.json renv/settings.json

# Copy the rest of the pipeline code
COPY interpolate.R interpolate.R
COPY run_update.sh run_update.sh

# Install renv and restore the project library
RUN Rscript -e 'install.packages(c("renv", "BiocManager"))'
RUN Rscript -e 'renv::restore(lockfile = "renv.lock", repos = NULL)'