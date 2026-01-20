# nvs-certgen

Small Docker helper app that generates a self-signed HTTPS certificate and exits. Designed for use with Docker Compose: run once to populate a shared volume, then mount that volume in Nginx.

## Files

- `generate-cert.sh` generates the cert if it does not already exist.
- `Dockerfile` builds the image that runs the script and exits.
- `publish.ps1` builds, tags, and pushes the image to a private registry.

## Environment variables

- `CERT_HOSTNAME` (required): Hostname used in CN and SAN.
- `CERT_DIR` (optional, default `/certs`): Directory to place cert files.
- `CERT_FILE` (optional, default `tls.crt`): Certificate file name or absolute path.
- `KEY_FILE` (optional, default `tls.key`): Private key file name or absolute path.
- `CERT_DAYS` (optional, default `365`): Certificate validity in days.
- Cert files are created with `umask 022` so other containers can read them.

## Compose example

```yaml
services:
  nvs-certgen:
    image: my-registry.local/nvs-certgen:latest
    environment:
      CERT_HOSTNAME: example.local
    volumes:
      - certs:/certs

  nginx:
    image: nginx:alpine
    depends_on:
      - nvs-certgen
    volumes:
      - certs:/certs:ro
    ports:
      - "443:443"

volumes:
  certs:
```

## Publish the image

The script will prompt for registry credentials on first run and save them
securely for the current Windows user, then reuse them on subsequent runs.

```powershell
.\publish.ps1 -Registry "my-registry.local" -ImageName "nvs-certgen" -Tag "latest"
```

Optional custom credential file path:

```powershell
.\publish.ps1 -Registry "my-registry.local" -ImageName "nvs-certgen" -Tag "latest" `
  -CredentialPath "$env:LOCALAPPDATA\nvs-certgen\registry.cred"
```
