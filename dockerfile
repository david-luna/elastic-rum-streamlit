# Following instructions from https://docs.streamlit.io/deploy/tutorials/docker
FROM python:3.12-slim

WORKDIR /app

RUN apt-get update && apt-get install -y \
    build-essential \
    gettext \
    && rm -rf /var/lib/apt/lists/*

COPY . .

RUN pip3 install -r requirements.txt

# inject the RUM agent into the main html file
ARG ELASTIC_APM_SERVER_URL
ENV ELASTIC_APM_SERVER_URL=${ELASTIC_APM_SERVER_URL}
RUN chmod +x /app/inject-rum-agent.sh && /app/inject-rum-agent.sh

EXPOSE 8501

HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health

ENTRYPOINT ["streamlit", "run", "main.py", "--server.port=8501", "--server.address=0.0.0.0"]