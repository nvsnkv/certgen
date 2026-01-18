#!/bin/sh
set -eu

HOSTNAME="${CERT_HOSTNAME:-}"
if [ -z "$HOSTNAME" ]; then
  echo "CERT_HOSTNAME is required" >&2
  exit 1
fi

CERT_DIR="${CERT_DIR:-/certs}"
CERT_FILE="${CERT_FILE:-tls.crt}"
KEY_FILE="${KEY_FILE:-tls.key}"
CERT_DAYS="${CERT_DAYS:-365}"

case "$CERT_FILE" in
  /*) CERT_PATH="$CERT_FILE" ;;
  *) CERT_PATH="$CERT_DIR/$CERT_FILE" ;;
esac

case "$KEY_FILE" in
  /*) KEY_PATH="$KEY_FILE" ;;
  *) KEY_PATH="$CERT_DIR/$KEY_FILE" ;;
esac

if [ -f "$CERT_PATH" ] && [ -f "$KEY_PATH" ]; then
  echo "Certificate already exists at $CERT_PATH"
  exit 0
fi

mkdir -p "$CERT_DIR"
umask 077

openssl req \
  -x509 \
  -nodes \
  -newkey rsa:2048 \
  -days "$CERT_DAYS" \
  -keyout "$KEY_PATH" \
  -out "$CERT_PATH" \
  -subj "/CN=$HOSTNAME" \
  -addext "subjectAltName=DNS:$HOSTNAME"

echo "Generated certificate at $CERT_PATH"
