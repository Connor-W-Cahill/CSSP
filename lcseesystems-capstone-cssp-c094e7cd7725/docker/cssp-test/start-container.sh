#!/bin/bash

# Run the docker container named cssp-test
#   Mount ~/railsapp on host to location in container
docker run \
    --env-file=secrets.env \
    -i -t cssp-test /bin/bash


