#!/bin/bash

# Inject production database from cssp-prod folder into running container
CONTAINERID=$(docker ps | grep cssp-prod | cut -f1 -d" ")
docker cp ./production.sqlite3 $CONTAINERID:/railsapp/cssp/db

# Force restart the container
docker exec -d $CONTAINERID /bin/bash "cd tmp && touch restart.txt"
