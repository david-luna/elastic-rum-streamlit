# elastic-otel-streamlit

Proof of concept for running [Streamlit](https://streamlit.io/) with Elastic Distributions of OpenTelemetry (EDOT) on both the server and the browser. The Python app is wrapped with `opentelemetry-instrument` and exports traces to your OTLP endpoint. An nginx reverse proxy serves the app on port 8080, injects the browser SDK into HTML responses, and exposes `/collector/` on the same origin so RUM data can reach Elastic without CORS issues.

## Requirements

- [Docker](https://www.docker.com/) and [Docker Compose](https://docs.docker.com/compose/) (Compose V2, `docker compose`)
- An Elastic deployment that accepts OTLP (for example Elastic Cloud Serverless with an OTLP ingest URL and API key)

## Quick start

1. Clone this repository and change into its root directory.

2. Create a `.env` file in the project root (see [Environment configuration](#environment-configuration) below).

3. (Optional) Adjust browser instrumentation in [`app/edot-script.html`](app/edot-script.html). The proxy injects this file into every HTML page served from the app.

4. Build and start the stack:

   ```bash
   docker compose build
   docker compose up
   ```

5. Open the app at [http://localhost:8080](http://localhost:8080).

   - `/` — Streamlit application (Python telemetry via EDOT)
   - `/collector/` — OTLP proxy to your Elastic ingest endpoint (browser telemetry)

To rebuild after changing `.env` or `app/edot-script.html`, run `docker compose build` again. OTLP settings and the inject snippet are baked into the images at build time.

### Build the app image only

To build only the Streamlit image (without the proxy), use the helper script in `app/`:

```bash
cd app
cp ../.env .env   # or set ENV_FILE to your root .env
./build.sh streamlit-app
docker run -p 8501:8501 streamlit-app
```

The app is then available at [http://localhost:8501](http://localhost:8501) without nginx or browser injection.

## Environment configuration

Docker Compose reads a `.env` file from the repository root when you run `docker compose build` or `docker compose up`. Use it to pass OpenTelemetry settings into the **app** and **proxy** image builds.

Create `.env` in the project root (it is listed in `.gitignore` and should not be committed):

```bash
touch .env
```

### Example `.env`

```bash
OTEL_LOG_LEVEL=info
OTEL_RESOURCE_ATTRIBUTES=service.name=streamlit-app

# OTLP ingest URL (no trailing slash)
OTEL_EXPORTER_OTLP_ENDPOINT=https://your-deployment.ingest.region.aws.elastic.cloud

# Used by the app image (Python SDK) — full Authorization header value
OTEL_EXPORTER_OTLP_HEADERS=Authorization=ApiKey your-api-key-here

# Used by the proxy image (nginx → /collector/) — same key, without the "Authorization=" prefix
OTEL_EXPORTER_OTLP_API_KEY=ApiKey your-api-key-here
```

You may prefix lines with `export`; Compose accepts both forms.

### Variable reference

| Variable | Used by | Description |
|----------|---------|-------------|
| `OTEL_LOG_LEVEL` | App | OpenTelemetry log level for the Python SDK (for example `info`, `debug`). |
| `OTEL_RESOURCE_ATTRIBUTES` | App | Resource attributes for Python telemetry (for example `service.name=streamlit-app`). |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | App, proxy | Base URL of your OTLP ingest endpoint. Baked into the app environment and into nginx for `/collector/`. |
| `OTEL_EXPORTER_OTLP_HEADERS` | App | Header string for the Python exporter, typically `Authorization=ApiKey <key>`. |
| `OTEL_EXPORTER_OTLP_API_KEY` | Proxy | Value sent as the `Authorization` header when proxying browser OTLP to Elastic (for example `ApiKey <key>`). |

The **app** service uses the `OTEL_*` variables as Docker build args and runtime environment variables for `opentelemetry-instrument`.

The **proxy** service uses `OTEL_EXPORTER_OTLP_ENDPOINT` and `OTEL_EXPORTER_OTLP_API_KEY` at build time to generate nginx configuration. It also injects [`app/edot-script.html`](app/edot-script.html) into HTML from the app (configurable via the `INJECT_HEAD_FILE` build arg in [`docker-compose.yml`](docker-compose.yml)).

### After changing `.env`

Rebuild the images so new values are applied:

```bash
docker compose build
docker compose up
```

If you only change `app/edot-script.html`, rebuilding the proxy is enough:

```bash
docker compose build proxy
docker compose up
```

### Alternative: environment variables without a file

Instead of a `.env` file, you can export variables in your shell or pass a file explicitly:

```bash
export OTEL_EXPORTER_OTLP_ENDPOINT=https://your-deployment.ingest.example.com
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=ApiKey your-key"
export OTEL_EXPORTER_OTLP_API_KEY="ApiKey your-key"
docker compose build
```

```bash
docker compose --env-file /path/to/my.env up
```
