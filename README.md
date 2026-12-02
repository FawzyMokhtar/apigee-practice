# Apigee practice: secured proxy with CI/CD

`mock-oauth` proxy plus the `shared-flow-security` shared flow:
OAuth 2.0 client credentials, scopes, spike arrest, product quota,
response caching, KVM, threat protection and a target server.

## Required in the environment before deploying

- Target server `mock-backend`
- Encrypted KVM `backend-config` with entry `backend-api-key`
- API products that include `mock-oauth`, with `read` / `write` scopes
- The separate `oauth` token proxy (not in this repo)

## Deploy

    bash deploy.sh
