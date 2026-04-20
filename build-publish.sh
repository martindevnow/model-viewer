#!/bin/bash

docker image build -t  jidoukaidanki/model-viewer-frontend:latest ./frontend

docker image build -t  jidoukaidanki/model-viewer-backend:latest ./backend

docker push jidoukaidanki/model-viewer-frontend:latest

docker push jidoukaidanki/model-viewer-backend:latest