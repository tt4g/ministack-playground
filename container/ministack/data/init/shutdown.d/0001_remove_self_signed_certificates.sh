#!/usr/bin/env sh

set -eu

# Remove MiniStack self-signed certificate files.
# See #  See https://github.com/ministackorg/ministack/blob/v1.6.2/ministack/core/tls.py#L154-L202
for cert_file in /tmp/ministack-tls/server.crt \
                /tmp/ministack-tls/server.key
do
    if [ -f "$cert_file" ]; then
        rm "$cert_file"
    fi
done
