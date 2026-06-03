# Following instructions from https://docs.streamlit.io/deploy/tutorials/docker
FROM python:3.12-slim

WORKDIR /app

RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

COPY . .

ARG OTEL_LOG_LEVEL
ARG OTEL_RESOURCE_ATTRIBUTES
ARG OTEL_EXPORTER_OTLP_ENDPOINT
ARG OTEL_EXPORTER_OTLP_HEADERS

ENV OTEL_LOG_LEVEL=${OTEL_LOG_LEVEL}
ENV OTEL_RESOURCE_ATTRIBUTES=${OTEL_RESOURCE_ATTRIBUTES}
ENV OTEL_EXPORTER_OTLP_ENDPOINT=${OTEL_EXPORTER_OTLP_ENDPOINT}
ENV OTEL_EXPORTER_OTLP_HEADERS=${OTEL_EXPORTER_OTLP_HEADERS}

RUN pip3 install -r requirements.txt
RUN pip3 install elastic-opentelemetry
RUN edot-bootstrap --action=install
RUN chmod +x edot-inject.sh && ./edot-inject.sh

EXPOSE 8501

HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health

ENTRYPOINT ["opentelemetry-instrument", "streamlit", "run", "main.py", "--server.port=8501", "--server.address=0.0.0.0"]
