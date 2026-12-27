# Apicurio Registry (Java 21, as the official image of Apicurio)
# Base image: Ubuntu 22.04, Java 21 (headless JRE), mitmproxy and the RESTgym infrastructure (see infrastructure/api/Dockerfile)
FROM restgym/api-base:java21

# The API: its executable, its specifications and scripts
COPY ./apis/apicurio-registry/ /api/

# The classes of the API, extracted from its executable to compute the code coverage
RUN python3 /infrastructure/api/extract-classes.py io.apicurio

# Startup script (in /api): starts the API, the collection of code coverage and the proxy (see infrastructure/api/restgym-api.sh)
ENTRYPOINT ["bash", "/api/entrypoint.sh"]
