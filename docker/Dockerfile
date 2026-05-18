FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      faust \
      puredata-dev \
      build-essential \
      ca-certificates \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /patch
