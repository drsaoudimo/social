FROM debian:bookworm-slim

ARG XRAY_VERSION=26.11.9

RUN apt-get update \
    && apt-get install -y --no-install-recommends bash ca-certificates curl unzip nginx gettext-base \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL "https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VERSION}/Xray-linux-64.zip" -o /tmp/xray.zip \
    && unzip -q /tmp/xray.zip xray -d /usr/local/bin \
    && chmod 0755 /usr/local/bin/xray \
    && rm -f /tmp/xray.zip

COPY xray-config.json.template /etc/xray/config.json.template
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

ENV PORT=8080 \
    WS_PATH=/@pycorav1

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
