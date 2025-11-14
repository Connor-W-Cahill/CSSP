#!/bin/bash

# Name of Container
CONTAINER_NAME="cssp-dev"

#Obtain "ID ImageName State" of container whose image is named CONTAINER NAME
docker_container_info=$( docker ps --all --format "{{.ID}} {{.Image}} {{.State}}" | grep "$CONTAINER_NAME" )
docker_container_id=$(echo "$docker_container_info" | cut -d' ' -f 1)
docker_container_state=$(echo "$docker_container_info" | cut -d' ' -f 3)

#Start the container if it is not running
if [[ "$docker_container_state" != "running" ]]; then
    docker start "$docker_container_id"
fi