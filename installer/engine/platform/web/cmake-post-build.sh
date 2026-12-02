#!/bin/bash

echo "-- Building HTML files..."

echo "-- Engine Path"
echo "${ENGINE_PATH}"

echo "-- Sandbox Path (test this for ide and external)"
sandbox_path=$(pwd)
echo "${sandbox_path}"

# Copy our 'template.html' into the output folder as 'index.html'.
cp "${ENGINE_PATH}/installer/engine/platform/web/template.html" "${sandbox_path}/builds/web/index.html"
cp "${ENGINE_PATH}/installer/engine/platform/web/StartLocalWebServer.sh" "${sandbox_path}/builds/StartLocalWebServer.sh"
cp "${ENGINE_PATH}/installer/engine/platform/web/icon.png" "${sandbox_path}/builds/web/icon.png"
# Navigate into the output folder then start a simple server and open it.
#pushd builds/web
#  http-server

#python3  -m http.server 1233 & open http://localhost:1233

# For mac (kill's the old server)
#lsof -nti:8002 | xargs kill -9

#python -m SimpleHTTPServer 8002 #& open http://localhost:8001
#sudo nc -lk -p 8001 -c 'nc localhost 8000 | sed "s|application/octet-stream|application/wasm|g"'
#popd
#lsof -nti:8002 | xargs kill -9

#  python -m SimpleHTTPServer 8000
#  sudo lsof -t -i:8000 | xargs kill -9
#  python -m SimpleHTTPServer 8000 &
#  sudo nc -lk -p 8001 -c 'nc localhost 8000 | sed "s|application/octet-stream|application/wasm|g"'
#popd
