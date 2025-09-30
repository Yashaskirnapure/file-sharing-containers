# File Sharing Containers

Docker setup for **MinIO** and **PostgreSQL** used by the File Sharing Service.

---

## Setup
### Start Services

```bash
docker compose up -d
```

### Configure MinIO Webhook (run once)
```bash
docker exec -it minio sh -c '
mc alias set myminio http://localhost:9000 minioadmin minioadmin123 &&
mc mb myminio/file-sharing-service --ignore-existing &&
mc admin config set myminio notify_webhook:primary endpoint="http://host.docker.internal:5000/api/webhooks/minio" queue_limit="10" &&
mc admin service restart myminio
'
```

Wait ~10 seconds.

### Add event notifications
```bash
docker exec -it minio sh -c '
mc alias set myminio http://localhost:9000 minioadmin minioadmin123 &&
mc event add myminio/file-sharing-service arn:minio:sqs::primary:webhook --event put,delete
'
```

### Verify
```bash
docker exec minio sh -c '
mc alias set myminio http://localhost:9000 minioadmin minioadmin123 &&
mc event list myminio/file-sharing-service
'
```

## Access

| Service | URL / Port | User | Password |
|----------|-------------|------|-----------|
| **MinIO Console** | [http://localhost:9001](http://localhost:9001) | `minioadmin` | `minioadmin123` |
