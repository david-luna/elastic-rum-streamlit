# elastic-rum-streamlit

PoC of integration between Elastic RUM agent and Streamlit. It uses the sample code from
https://docs.streamlit.io/get-started/tutorials/create-a-multipage-app and tries to add
Elastic's RUM agent using [st.html](https://docs.streamlit.io/develop/api-reference/text/st.html)

## Requirements

In order to run this app you need:

- [Docker](https://www.docker.com/) installed
- An Elastic stack with APM server available.

## Quick start

- Create a `.streamlit/secrets.toml` file. You can copy the example file placed in the same folder.
- Set the `serverUrl` value to your APM server URL.
- Open the terminal in the root folder and:
  - run `docker build -t streamlit-app .` to build an image with the app
  - run `docker run -p 8501:8501 streamlit-app ` to run the app.

You application will be available at http://0.0.0.0:8501
