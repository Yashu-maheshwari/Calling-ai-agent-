# Current Dograh Installation Snapshot

This snapshot details the configuration state of the local Dograh environment at `C:\Users\user\dograh` as of August 21, 2026.

---

## Technical Details

### 1. Dograh Version
* **Git Commit**: `b32187d839c2262fb5ac51730fd577a8f0c410a3`
* **Commit Date**: `2026-08-20`
* **Details**: Upstream repository base is tracked to commit `b32187d839c2262fb5ac51730fd577a8f0c410a3` (docs: update community Slack invite link).

### 2. Docker Containers & Environment
* **Postgres Container**: `dograh-postgres-1`
  * Image: `pgvector/pgvector:pg17`
  * Exposed Ports: `5432:5432`
  * Named Volume: `postgres_data`
* **Redis Container**: `dograh-redis-1`
  * Image: `redis:7`
  * Exposed Ports: `6379:6379`
  * Named Volume: `redis_data`
* **MinIO Container**: `minio`
  * Image: `minio/minio`
  * Exposed Ports: `127.0.0.1:9000-9001:9000-9001`
  * Named Volume: `minio-data`
* **API Container**: `dograh-api-1`
  * Image: `ghcr.io/dograh-hq/dograh-api:latest`
  * Exposed Ports: `8000:8000`
* **UI Container**: `dograh-ui-1`
  * Image: `ghcr.io/dograh-hq/dograh-ui:latest`
  * Exposed Ports: `3010:3010`
* **Tunnel Container**: `cloudflared-tunnel`
  * Image: `cloudflare/cloudflared:latest`
  * Exposed Ports: `2000:2000`

### 3. Database State Schema (Relational Tables)
Configuration and execution state are distributed across:
* `workflows`: Root table defining names, IDs, and organizations.
* `workflow_definitions`: JSON layout and prompt definitions (`workflow_json`), along with context default inputs.
* `organization_configurations`: API key mapping (`MODEL_CONFIGURATION_V2`).
* `telephony_configurations`: Integration profiles linking SIP providers.
* `telephony_phone_numbers`: Caller-ID mappings (currently unassigned).
* `api_keys`: Access keys for secure Apps Script API request routing.

### 4. Workflow Configuration & Definitions
* **Workflow ID**: `1`
* **Workflow Name**: `AME Bazaar Customer Festival Greeting & Support - outbound`
* **Workflow UUID**: `6773f0b3-65c3-4b2f-b05b-c4a481b4c23b`
* **Voice Selected**: `Arushi - Hinglish Speaker` (dg_voice_6e30d8477e1036594a34)
* **Language Setting**: `hi` (Hindi)
* **Max Duration Configured**: `300` (must be updated to `60` seconds)
* **Trigger Direction**: `outbound`

### 5. Telephony Configuration
* **Provider**: `cloudonix` (Dograh Cloudonix SIP)
* **Role**: Configured as default outbound telephony route (`is_default_outbound = true`).

---

## Categorized Migration Strategy

### A. Reproducible Configuration
* Docker network definitions, container names, and port layouts.
* Upstream git commit pinning (`b32187d839c2262fb5ac51730fd577a8f0c410a3`).
* Workflow JSON structure mappings.
* Database initialization table definitions (`users`, `workflows`, etc.).

### B. Secrets Supplied Separately
* Database access passwords (`POSTGRES_PASSWORD`).
* MinIO credentials (`MINIO_ROOT_USER`, `MINIO_ROOT_PASSWORD`).
* JWT encryption hashes (`OSS_JWT_SECRET`).
* Telephony SIP provider accounts, SIP domains, passwords, and custom tokens.
* Master model provider API keys.
* REST API keys generated for Google Apps Script authorization.

### C. Runtime-Generated State
* Call session logs (`workflow_runs`).
* Trigger tracking tables (`queued_runs`).
* Presigned voice recording files inside S3/MinIO volumes.

### D. Data that must NEVER enter Git
* The `.env` file holding active local system passwords.
* Customer phone logs, names, or addresses.
* Active telephony provider credentials (must remain in private environment files or script properties).
* Database binary storage directories.

### E. Files/Configuration We Should Migrate
* Customized `docker-compose.yaml`.
* Cleaned `workflow_1.json` definition (strip `"Sam"`, replace with `{{greeting}}`).
* Database seed scripts `database/init_db.sql`.
* Automating setup scripts (`setup/setup-windows.ps1`, `setup/start.ps1`, `setup/stop.ps1`, `setup/health-check.ps1`).

### F. Files/Configuration We Should NOT Migrate
* Named docker volumes binary contents.
* Upstream Dograh repo clone folders.
* Web-facing SSL certificate files (`.crt`, `.key`).

### G. Minimum Requirements for Reproduction
1. **Host environment**: Windows 10/11 Desktop running Docker Engine (WSL2 backend).
2. **Pinned Docker tag**: Fetch API/UI containers matching the pinned commit context.
3. **Seed database**: Apply `init_db.sql` seeder to recreate the default organization context, Workflow ID 1 template definitions, and mock cloudonix configuration.
4. **Telephony config placeholder**: Inject a placeholder row into `telephony_configurations` ready for manual credential assignment inside the local UI panel.
