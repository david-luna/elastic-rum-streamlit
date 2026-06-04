FROM nginx:alpine

ARG OTEL_EXPORTER_OTLP_ENDPOINT
ARG OTEL_EXPORTER_OTLP_API_KEY
ARG INJECT_HEAD_FILE=app/edot-script.html

COPY proxy/nginx.conf.template /tmp/nginx.conf.template
COPY proxy/embed-inject.py /tmp/embed-inject.py
COPY ${INJECT_HEAD_FILE} /tmp/inject-head.html

RUN apk add --no-cache gettext python3 && \
    python3 /tmp/embed-inject.py \
      /tmp/inject-head.html \
      /etc/nginx/inject \
      /tmp/nginx.conf.template \
      /tmp/nginx.conf.tpl && \
    OTEL_EXPORTER_OTLP_ENDPOINT="${OTEL_EXPORTER_OTLP_ENDPOINT}" \
    OTEL_EXPORTER_OTLP_API_KEY="${OTEL_EXPORTER_OTLP_API_KEY}" \
    OTEL_COLLECTOR_HOST="$(printf '%s\n' "${OTEL_EXPORTER_OTLP_ENDPOINT}" | sed -e 's|^[a-zA-Z][a-zA-Z0-9+.-]*://||' -e 's|/.*||' -e 's|:.*||')" && \
    export OTEL_EXPORTER_OTLP_ENDPOINT OTEL_EXPORTER_OTLP_API_KEY OTEL_COLLECTOR_HOST && \
    envsubst '${OTEL_EXPORTER_OTLP_ENDPOINT} ${OTEL_EXPORTER_OTLP_API_KEY} ${OTEL_COLLECTOR_HOST}' \
      < /tmp/nginx.conf.tpl > /etc/nginx/conf.d/default.conf && \
    sed -i 's/\$\$/\$/g' /etc/nginx/conf.d/default.conf && \
    rm /tmp/nginx.conf.template /tmp/nginx.conf.tpl /tmp/inject-head.html /tmp/embed-inject.py && \
    apk del gettext python3

EXPOSE 80
