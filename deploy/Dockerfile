# Chapter 7: write a multi-stage Dockerfile here.
#
# Goals (see chapters/07-launch-day/README.md):
#   - stage 1 builds bin/vault from vendor/, with no network
#   - stage 2 is distroless or scratch, and the final image is under 30 MB
#   - the vault reads its settings from VAULT_* environment variables
#   - GET /healthz answers 200 inside the container
