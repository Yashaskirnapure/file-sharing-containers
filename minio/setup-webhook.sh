#!/bin/sh
set -e

echo "Waiting for MinIO to be ready..."
sleep 10

echo "Configuring MinIO client..."
mc alias set myminio http://minio:9000 ${MINIO_ROOT_USER} ${MINIO_ROOT_PASSWORD}

echo "Creating bucket if it doesn't exist..."
mc mb myminio/${MINIO_BUCKET} --ignore-existing

echo "Configuring webhook notification..."
mc admin config set myminio notify_webhook:primary \
  endpoint="${WEBHOOK_ENDPOINT}" \
  queue_limit="10" \
  queue_dir="/tmp/minio-events"

echo "Restarting MinIO to apply configuration..."
mc admin service restart myminio

echo "Waiting for MinIO to restart..."
sleep 10

echo "Adding event notifications to bucket..."
mc event add myminio/${MINIO_BUCKET} arn:minio:sqs::primary:webhook \
  --event put,delete

echo "MinIO webhook configuration completed!"
echo "Verifying configuration..."
mc event list myminio/${MINIO_BUCKET}