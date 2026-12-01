FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates \
       curl \
       libicu70 \
       libssl3 \
       libglib2.0-0 \
       zlib1g \
    && rm -rf /var/lib/apt/lists/*

# playit.gg agent provides the UDP tunnel (Railway has no inbound UDP).
RUN curl -fsSL -o /usr/local/bin/playit \
    https://github.com/playit-cloud/playit-agent/releases/download/v2.1.0/playit-linux-amd64 \
    && chmod +x /usr/local/bin/playit

RUN mkdir -p /opt/server

# Public artifact published by the game repo's Linux Dedicated Server workflow.
ADD https://github.com/idofone3/Savitri/releases/download/server-latest/server-linux.tar.gz /tmp/server-linux.tar.gz
RUN tar -xzf /tmp/server-linux.tar.gz -C /opt/server \
    && rm -f /tmp/server-linux.tar.gz \
    && chmod +x /opt/server/SavitriServer.x86_64

COPY start.sh /opt/server/start.sh
RUN chmod +x /opt/server/start.sh

EXPOSE 7777/udp

ENV SERVER_PORT=7777
ENV SERVER_EXECUTABLE=/opt/server/SavitriServer.x86_64

CMD ["/opt/server/start.sh"]
