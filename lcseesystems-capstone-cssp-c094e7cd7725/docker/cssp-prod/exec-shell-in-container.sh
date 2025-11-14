#!/bin/bash

CONTAINERID=$(docker ps | grep cssp-prod | cut -f1 -d" ")
docker exec -it $CONTAINERID /bin/bash
