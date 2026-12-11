#!/bin/bash
service_dir=$(cd "$(dirname "$0")" && pwd) || exit 1
CUSTOM_CODE_DIR="${CUSTOM_CODE_DIR:-$service_dir/scripts}" \
  APP_CONFIG_FILE="${APP_CONFIG_FILE:-$service_dir/../../../examples/frontend.json}" \
  exec node --watch "$service_dir/index.js" 8080
