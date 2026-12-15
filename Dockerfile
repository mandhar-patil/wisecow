FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      fortune-mod fortunes-min cowsay netcat-openbsd && \
    rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

RUN useradd -u 1000 -m wisecow
WORKDIR /app
COPY wisecow.sh .
RUN chmod +x wisecow.sh && chown -R wisecow:wisecow /app
USER 1000

EXPOSE 4499
CMD ["./wisecow.sh"]
