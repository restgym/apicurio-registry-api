#!/usr/bin/env bash
# Starts Apicurio Registry in RESTgym: see /infrastructure/api/restgym-api.sh

source /infrastructure/api/restgym-api.sh

# Default configuration (in-memory H2 storage, no authentication), with the Java options of the official image
# Enable all the optional features that do not need external services, otherwise their operations return 404, 405 or 409
restgym_run_api 8080 \
    java -javaagent:/infrastructure/jacoco/org.jacoco.agent-0.8.12-runtime.jar=includes=io.apicurio.*,output=tcpserver,port=12345,address=127.0.0.1 \
        -Dfile.encoding=UTF-8 \
        -Dquarkus.http.host=0.0.0.0 \
        -Djava.util.logging.manager=org.jboss.logmanager.LogManager \
        -Dapicurio.rest.deletion.group.enabled=true \
        -Dapicurio.rest.deletion.artifact.enabled=true \
        -Dapicurio.rest.deletion.artifact-version.enabled=true \
        -Dapicurio.rest.mutability.artifact-version-content.enabled=true \
        -Dapicurio.usage.telemetry.enabled=true \
        -Dapicurio.a2a.enabled=true \
        -Dapicurio.mcp-tools.enabled=true \
        -Dapicurio.ai-catalog.enabled=true \
        -Dapicurio.ard.enabled=true \
        -jar /api/quarkus-app/quarkus-run.jar
