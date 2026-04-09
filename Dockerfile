FROM dhi.io/dotnet:10-sdk-alpine3.23

# Utility
RUN apk add --no-cache fd bash

# Set the working directory in the container
WORKDIR /app

# Copy application code
COPY . .

# Fix global.json SDK version dynamically
# Fix BuildChecker error on missing git
RUN set -eux; \
    cd /tmp; \
    VERSION=$(dotnet --version); \
    cd /app; \
    fd -t f global.json /app -x sed -i "s/\"version\": *\"[^\"]*\"/\"version\": \"${VERSION}\"/g" {}; \
    sed -i 's|<Exec Command="git submodule update --init --recursive"/>|<Exec Command="git submodule update --init --recursive" ContinueOnError="WarnAndContinue"/>|g' BuildChecker/BuildChecker.csproj

# Build the application
RUN bash Scripts/sh/buildAllDebug.sh
