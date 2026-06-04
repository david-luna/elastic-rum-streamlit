FROM nginx:alpine

ARG OTEL_EXPORTER_OTLP_ENDPOINT
ARG OTEL_EXPORTER_OTLP_API_KEY

COPY nginx.conf.template /tmp/nginx.conf.template

RUN apk add --no-cache gettext && \
    OTEL_EXPORTER_OTLP_ENDPOINT="${OTEL_EXPORTER_OTLP_ENDPOINT}" \
    OTEL_EXPORTER_OTLP_API_KEY="${OTEL_EXPORTER_OTLP_API_KEY}" \
    OTEL_COLLECTOR_HOST="$(printf '%s\n' "${OTEL_EXPORTER_OTLP_ENDPOINT}" | sed -e 's|^[a-zA-Z][a-zA-Z0-9+.-]*://||' -e 's|/.*||' -e 's|:.*||')" && \
    export OTEL_EXPORTER_OTLP_ENDPOINT OTEL_EXPORTER_OTLP_API_KEY OTEL_COLLECTOR_HOST && \
    envsubst '${OTEL_EXPORTER_OTLP_ENDPOINT} ${OTEL_EXPORTER_OTLP_API_KEY} ${OTEL_COLLECTOR_HOST}' \
      < /tmp/nginx.conf.template > /etc/nginx/conf.d/default.conf && \
    sed -i 's/\$\$/\$/g' /etc/nginx/conf.d/default.conf && \
    rm /tmp/nginx.conf.template && \
    apk del gettext

EXPOSE 80
