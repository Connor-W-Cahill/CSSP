#!/bin/bash
# Create tarball of cssp source to inject into container during build
if [ -f "cssp.tar.bz2" ];
then
    rm -rf cssp.tar.bz2
fi
tar -C ../../railsapp -cvf cssp.tar.bz2 cssp


docker build --no-cache -t cssp-test .

rm cssp.tar.bz2

