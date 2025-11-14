#!/bin/bash

# Remove the running container regardless of state
CONTAINERID=$(docker ps | grep cssp-prod | cut -f1 -d" ")
docker rm -f $CONTAINERID

# Clean out all images and free up space
docker system prune -a
