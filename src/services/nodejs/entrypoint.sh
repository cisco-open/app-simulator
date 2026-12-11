#!/bin/bash
SERVICE_DEFAULT_PORT=${SERVICE_DEFAULT_PORT:-8080}
echo "Running server on :${SERVICE_DEFAULT_PORT}"
exec node index.js "${SERVICE_DEFAULT_PORT}"
