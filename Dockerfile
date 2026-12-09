FROM r-base:4.6.2

ENV DEBIAN_FRONTEND=noninteractive \
    JAVA_HOME=/usr/lib/jvm/default-java

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        default-jdk-headless \
        cmake \
        libcurl4-openssl-dev \
        libuv1-dev \
        libsodium-dev \
        libssl-dev \
        libxml2-dev \
    && R CMD javareconf \
    && Rscript -e "install.packages(c('plumber', 'jsonlite', 'zip', 'xlsx', 'DescTools', 'car', 'lmtest', 'rootSolve', 'R6'), repos='https://cloud.r-project.org')" \
    && Rscript -e "packages <- c('plumber', 'jsonlite', 'zip', 'xlsx', 'DescTools', 'car', 'lmtest', 'rootSolve', 'R6'); missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly=TRUE)]; if (length(missing)) stop('Failed to install required packages: ', paste(missing, collapse=', '))" \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

CMD ["Rscript", "run_api.R"]
