#!/bin/bash

if [ -f "cssp.tar.bz2" ];
then
    rm -rf cssp.tar.bz2
fi
tar -C ../../railsapp -cvf cssp.tar.bz2 cssp

docker build --no-cache -t cssp-prod .

rm cssp.tar.bz2

