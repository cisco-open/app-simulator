#!/bin/bash
service_dir=$(cd "$(dirname "$0")" && pwd) || exit 1
APP_CONFIG_FILE="${APP_CONFIG_FILE:-$service_dir/../../../examples/backend.json}" exec mvn -f "$service_dir/pom.xml" -e compile exec:java
