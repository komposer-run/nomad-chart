#!/bin/bash
set -e

# Start Docker daemon if not already running
if [ ! -S /var/run/docker.sock ]; then
    echo "Starting Docker daemon..."
    dockerd --host=unix:///var/run/docker.sock --host=tcp://0.0.0.0:2375 > /var/log/docker.log 2>&1 &
    
    # Wait for Docker to be ready
    timeout=30
    while ! docker info > /dev/null 2>&1; do
        timeout=$((timeout - 1))
        if [ $timeout -le 0 ]; then
            echo "Docker daemon failed to start within 30 seconds"
            exit 1
        fi
        echo "Waiting for Docker daemon to be ready..."
        sleep 1
    done
    echo "Docker daemon is ready"
fi

if [ "${1:0:1}" = '-' ]; then
    set -- nomad "$@"
fi

if [ "$1" = 'agent' ]; then
    shift
    set -- nomad agent "$@"
elif [ "$1" = 'version' ]; then
    set -- nomad "$@"
elif nomad --help "$1" 2>&1 | grep -q "nomad $1"; then
    set -- nomad "$@"
fi

exec "$@"

