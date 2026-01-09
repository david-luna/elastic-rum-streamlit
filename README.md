# elastic-rum-streamlit

PoC of integration between Elastic RUM agent and Streamlit. It uses the sample code from
https://docs.streamlit.io/get-started/tutorials/create-a-multipage-app and tries to add
Elastic's RUM agent using [st.html](https://docs.streamlit.io/develop/api-reference/text/st.html)

## Requirements

In order to run this app you need [Docker](https://www.docker.com/) installed.

# Quick start

To test this app just run the following commands

```sh
# build an image with the application
docker build -t streamlit-app .

# start a container from the image
docker run -p 8501:8501 streamlit-app 
```
