# elastic-rum-streamlit

PoC of integration between Elastic RUM agent and Streamlit. It uses the sample code from
https://docs.streamlit.io/get-started/tutorials/create-a-multipage-app and adds
Elastic's RUM agent by injecting the script into the static `index.html` file of
streamlit. This approach is documented in https://santacloud.dev/posts/injecting-to-head-with-streamlit/

## Requirements

In order to run this app you need:

- [Docker](https://www.docker.com/) installed
- An Elastic stack with APM server available.

## Quick start

- Open the terminal in the root folder and:
  - run `docker build -t streamlit-app --build-arg ELASTIC_APM_SERVER_URL={{serverUrl}} .` to build an image with the app. Replace `{{serverUrl}}` for the APM server's URL.
  - run `docker run -p 8501:8501 streamlit-app ` to run the app.

You application will be available at http://0.0.0.0:8501
