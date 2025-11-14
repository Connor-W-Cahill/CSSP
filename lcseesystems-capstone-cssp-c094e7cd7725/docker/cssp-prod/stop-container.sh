#!/bin/bash
docker ps
CONTAINERID=$(docker ps | grep cssp-prod | cut -f1 -d" ")
echo "Stopping ${CONTAINERID}"
docker stop ${CONTAINERID}
echo "Stopped ${CONTAINERID}"
docker ps
