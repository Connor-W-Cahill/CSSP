#!/bin/bash

# Run the docker container named cssp-dev-cr
#   Mount ~/railsapp on host to location in container
docker run \
    -v ${HOME}/capstone-cssp/railsapp:/railsapp \
     -p 0.0.0.0:3000:3000 \
    --env-file=secrets.env \
    -i -t cssp-dev run-cssp-dev.sh
