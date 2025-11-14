#!/bin/bash -i

# Run the docker container named cssp-prod
#   Mount ~/railsapp on host to location in container
docker run \
    -p 0.0.0.0:443:443 \
    -p 0.0.0.0:80:80 \
    --env-file=secrets.env \
    -d cssp-prod run-cssp-prod.sh

