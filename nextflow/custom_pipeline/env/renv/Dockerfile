# Imagen base, con versión fija
FROM rocker/r-ver:4.6.1

# Etiquetas informativas (opcional)
LABEL maintainer="Ghobi" version="1.0"

# Librerías del sistema para compilar paquetes de R
RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4-openssl-dev libssl-dev libxml2-dev \
    libuv1-dev \
    && rm -rf /var/lib/apt/lists/*

# renv
RUN R -e 'install.packages("renv", repos="https://cloud.r-project.org")'

# Restaurar los paquetes del lockfile en la biblioteca del sistema
COPY renv.lock /tmp/renv.lock
RUN R -e 'renv::restore(lockfile="/tmp/renv.lock", library="/usr/local/lib/R/site-library", prompt=FALSE)'

WORKDIR /data
