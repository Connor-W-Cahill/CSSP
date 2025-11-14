#!/bin/bash
#
# Example Usage to grab routes.rb file:
# ./cp-file-from.container.sh /railsapp/cssp/config/routes.rb

CONTAINERID=$(docker ps | grep cssp-test | cut -f1 -d" ")
docker cp $CONTAINERID:$1 .

