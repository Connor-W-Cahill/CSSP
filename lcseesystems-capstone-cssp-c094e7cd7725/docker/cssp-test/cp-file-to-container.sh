#!/bin/bash
#
# Example Usage to cp routes.rb file:
# ./cp-file-to-container.sh routes.rb

CONTAINERID=$(docker ps | grep cssp-test | cut -f1 -d" ")
docker cp $1 $CONTAINERID:$1

