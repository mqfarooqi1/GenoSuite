# GenoSuite as a web application.
#
# Run:  docker run --rm -p 3838:3838 ghcr.io/mqfarooqi1/genosuite
# then open http://localhost:3838
#
# This is the container equivalent of the Windows installer: it needs no local
# R installation, only Docker.
FROM rocker/r-ver:4.5.2

LABEL org.opencontainers.image.title="GenoSuite"
LABEL org.opencontainers.image.description="GenoSuite as a web application: numerical-genomics analytics (distance, clustering, ordination, diversity, Fst, kinship, LD, GWAS and genomic prediction)."
LABEL org.opencontainers.image.source="https://github.com/mqfarooqi1/GenoSuite"
LABEL org.opencontainers.image.licenses="MIT"

RUN apt-get update && apt-get install -y --no-install-recommends \
        libcurl4-openssl-dev libssl-dev libxml2-dev libfontconfig1-dev \
        libfreetype6-dev libpng-dev libtiff5-dev libjpeg-dev \
    && rm -rf /var/lib/apt/lists/*

RUN Rscript -e 'install.packages(c("shiny","bslib","DT","ggplot2","ape","vegan","readxl","glmnet","ranger","xgboost"), repos = "https://cloud.r-project.org")'
RUN Rscript -e 'install.packages("GSbench", repos = c("https://mqfarooqi1.r-universe.dev", "https://cloud.r-project.org"))'

COPY app /srv/genosuite/app
RUN Rscript -e 'invisible(parse("/srv/genosuite/app/app.R")); cat("app parses\n")'

EXPOSE 3838
CMD ["Rscript", "-e", "shiny::runApp('/srv/genosuite/app', host='0.0.0.0', port=3838, launch.browser=FALSE)"]
