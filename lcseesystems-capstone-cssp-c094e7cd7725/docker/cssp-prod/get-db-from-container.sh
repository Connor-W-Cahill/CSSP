#!/bin/bash

#Get production database out of a running container
CONTAINERID=$(docker ps | grep cssp-prod | cut -f1 -d" ")
docker cp $CONTAINERID:/railsapp/cssp/db/production.sqlite3 .
