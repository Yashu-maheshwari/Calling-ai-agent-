# Portable Architecture & Migration Plan: AME Bazaar Calling Agent Platform

This document outlines the architecture and blueprint to make the AME Bazaar AI Calling Agent platform fully portable, reproducible, and verifiable on any new Windows development environment.

---

## 1. Repository Architecture
The private repository `Yashu-maheshwari/Calling-ai-agent-` will serve as the single source of truth. It will be organized as follows:

```text
Calling-ai-agent-/
├── config/                     # Core configurations
│   ├── .env.example            # Environment variables template
│   └── workflow_1.json         # Master Workflow definition (no secrets)
├── database/                   # Initial DB schema and master bootstrap data
│   └── init_db.sql             # SQL script to seed DB with default workflow, configs, and dummy test row
├── integration/                # Google Sheets & Google Apps Script
│   ├── google_apps_script.js   # Script logic, polling engine, retry policies
│   └── sheet_schema.csv        # Definition of columns and settings
├── setup/                      # Windows automation scripts
│   ├── setup-windows.ps1       # Docker, volumes, directories, and .env verification
│   ├── start.ps1               # Docker compose runner
│   ├── stop.ps1                # Docker compose shutdown
│   └── health-check.ps1        # API, UI, and DB connection validator
├── docs/                       # Permanent architecture & reference documentation
│   └── PORTABLE_ARCHITECTURE.md# This plan
├── AGENTS.md                   # Core handbook for future AI agents
└── README.md                   # Quickstart instructions
```

---

## 2. Dograh Integration Strategy
To maintain long-term stability and keep the boundary clear:
* **Core Dograh**: Kept intact as an upstream dependency. We will lock the version to a pinned image tag (`latest` or specific release digest) in our customized `docker-compose.yaml`.
* **Submodule / Reference**: We will configure a custom AME Bazaar-specific Docker wrapper. If code modification in `/api/routes/telephony.py` is needed, we will patch it via a customized Dockerfile mount or clear overlay rather than rewriting the core codebase.

---

## 3. Files to Create
* `docs/PORTABLE_ARCHITECTURE.md`: Detailed portability and migration blueprint.
* `AGENTS.md`: Permanent manual for AI agents operating on this system.
* `config/.env.example`: Safe template containing default generated credentials.
* `database/init_db.sql`: Relational database seeding script to insert:
  - Default organization (ID: `1`)
  - Target workflow and prompt parameters (ID: `1`)
  - Hinglish voice overrides (`dg_voice_6e30d8477e1036594a34`)
  - Master model configurations (`MODEL_CONFIGURATION_V2`)
* `integration/google_apps_script.js`: Complete Google Apps Script polling engine with concurrency controls, approval gate, and retry policies.
* `setup/setup-windows.ps1`: Orchestration setup verifying prerequisites (Docker, Git, PowerShell execution policy) and creating default directory/volume mounts.
* `setup/start.ps1`: Automated service bootstrap running `docker compose up -d`.
* `setup/stop.ps1`: Graceful platform shutdown script.
* `setup/health-check.ps1`: End-to-end API validation script inspecting ports, testing route availability (`/api/v1/health`), and querying DB health.

---

## 4. Files to Migrate
* **Workflow JSON**: Export the current definition of Workflow `1` (which currently has `"Sam"` and will be cleaned to represent `"AME Bazaar"` with `{{greeting}}`).
* **Telephony Configuration**: Extract structural telephony configuration inputs (e.g., provider details) and store them in the `init_db.sql` migration script.

---

## 5. Secrets Required
To successfully deploy the platform, the following credentials must be set in the local `.env` file (these must never be checked into Git):
* `OSS_JWT_SECRET`: Random 256-bit hash for JWT token minting.
* `POSTGRES_PASSWORD`: Root credentials for database security.
* `REDIS_PASSWORD`: Password for task-locking Redis connection.
* `DOGRAH_SERVICE_KEY`: Key used by external integrations (like Apps Script) to trigger `/initiate-call`.
* Telephony-specific provider credentials (e.g., Twilio account SID, auth token).

---

## 6. New-Laptop Setup Flow
1. **Clone**: Run `git clone https://github.com/Yashu-maheshwari/Calling-ai-agent-`.
2. **Execute Setup**: Run `powershell -ExecutionPolicy Bypass -File setup/setup-windows.ps1`.
   * The script checks for Docker, sets up the workspace, generates secure `.env` secrets from `.env.example`, and configures persistent volumes.
3. **Launch Platform**: Run `powershell -ExecutionPolicy Bypass -File setup/start.ps1`.
   * Spins up containers, executes `init_db.sql` database seeds, and waits for ports to go live.
4. **Verify Health**: Run `powershell -ExecutionPolicy Bypass -File setup/health-check.ps1`.
   * Evaluates UI (`http://localhost:3010`) and API (`http://localhost:8000`), verifies Workflow `1` exists, and outputs configuration details.

---

## 7. Risks & Mitigation
* **Database Re-Keying**: Changing `POSTGRES_PASSWORD` after volumes are initialized does not alter the underlying PG storage password. *Mitigation*: Ensure setup scripts verify volume state before applying config updates.
* **Port Conflicts**: Port `5432` (Postgres) or `8000` (API) may be in use by existing software. *Mitigation*: The startup scripts will verify port availability before executing containers.
* **Telephony Config Variations**: Telephony SIP registration might require specific local configurations. *Mitigation*: Keep provider parameters generic in the initialization SQL, allowing setup override values via the dashboard UI.
* **Cost & Budget Risks**: Overrunning calling limits on unverified paid telephony setups. *Mitigation*: Adhere to the Zero-Spend approval gates mapped in `docs/COST_AND_RISK_POLICY.md`.

---

## 8. Permanent Zero-Cost & Low-Risk Rules
* **Zero-Cost-First**: All integrations must prioritize ₹0 software and infrastructure fees.
* **Telephony Pricing Verification**: Telephony costs must not be assumed. Cloudonix is treated as a paid service until free-tier routing is explicitly verified.
* **Zero-Spend Gate**: Before triggering calling integrations, verify the estimated cost, remaining free allowance, and require human approval.
* **Campaign Scaling Progression**: Strictly progress from browser voice tests -> 1 test call -> 10 calls -> 100 calls (each phase requires separate, explicit manual human approval).
* **Environment Isolation**: The currently working local Dograh path (`C:\Users\user\dograh`) must remain untouched.

---

## 9. Exact Next Implementation Step
1. Clean Workflow `1`'s JSON definition file (`workflow_1.json`) to:
   * Strip mentions of `"Sam"`.
   * Change greeting text to template variables `{{greeting}}`.
   * Save the JSON in the `config/` directory.
2. Edit `AGENTS.md` to document current behaviors.
