# CHANGELOG.md - Project Revision History

- **Last Updated:** 2026-08-21
- **Version:** 1.21.0
- **Owner:** AME Bazaar AI OS Core
- **Purpose:** Automatically and manually tracks all important architectural, code, and documentation changes in the repository.
- **Dependencies:** None
- **Status:** Active

---

## Change Log

### [1.22.0] - 2026-08-28
#### Added
- Implemented and integrated the Exotel telephony provider package (`config.py`, `__init__.py`, `provider.py`, `routes.py`, `serializers.py`, `transport.py`).
- Implemented all 15 required abstract methods in `ExotelProvider` to satisfy base abstract class `TelephonyProvider` validations.
- Enhanced `validate_phone_number` logic in `ExotelProvider` to support E.164 normalization checks during lookup.
- Fixed Exotel API endpoints to target the Singapore cluster (`api.exotel.com`) instead of the default India cluster (`api.in.exotel.com`).
- Integrated the missing mandatory `"To"` parameter (set to `from_number` / ExoPhone) in `provider.py` Connect call payload.
- Registered Exotel run modes and telephony channels in the backend system enums.
- Registered Exotel specifications, UI metadata forms, and request/response configuration schemas in the backend registry.
- Deployed the complete Exotel provider package and schema configurations to the production server.
- Resolved dynamic Node.js DNS/networking issues on the frontend container.
- Updated the frontend TypeScript client types and run mode constants to support Exotel.

### [1.21.0] - 2026-08-21
#### Added
- Conducted exhaustive audit of Dograh's architecture, APIs, data schemas, and workflows.
- Created `docs/PORTABLE_ARCHITECTURE.md` establishing the design strategy for portability, migration, and Google Apps Script integration.
- Created root-level `AGENTS.md` defining rules, constraints, and instructions for future AI coding agents.
- Created `docs/CURRENT_DOGRAH_SNAPSHOT.md` capturing the read-only state of the active local Dograh installation.
- Created `docs/COST_AND_RISK_POLICY.md` establishing the Zero-Cost-First constraints, risk matrix, and progression gates.
- Created `docs/FREE_TELEPHONY_FEASIBILITY.md` evaluating local/mobile telephony alternatives and cost/risk comparison.
- Implemented the telephony-agnostic campaign queue layer including MockTelephonyAdapter, CampaignQueueEngine, json-schema validations, shell start/health scripts, and the Node.js test suite.
- Created `google-apps-script/Code.gs` containing Sheets setup, phone validation, deduplication, human-in-the-loop approvals, and campaign dry-run execution.
- Created `docs/GOOGLE_APPS_SCRIPT_SETUP.md` explaining Google Spreadsheet integration and script setup.
- Updated `tests/telephony_tests.js` with Google Sheets and Apps Script mocks to run a 7,000-customer dry-run simulation locally.
- Generated fake 10-customer dataset `tests/mock_customers_10.csv` for copy-pasting during interactive dry-run setups.
- Conducted database scalability audit, ran local benchmarks up to 100,000 customers, and created `docs/CUSTOMER_SCALABILITY.md` mapping limits and migration gates.
- Configured Google Apps Script CLI automated deployment using clasp and updated `docs/GOOGLE_APPS_SCRIPT_SETUP.md`.
- Implemented case-insensitive and whitespace-safe normalization for campaign status and queue matching checks.
- Cleaned up local script naming duplication by replacing `Code.gs` with `Code.js` (clasp standard) and updating require references in test frameworks.
- Implemented active campaign ID fallback parameters and detailed diagnostic logging for Google Apps Script editor runs.
- Booted Dograh's docker container stack and confirmed local health checks on port 8000.
- Registered local development API key and default caller-ID in Postgres container.
- Initiated the first successful outbound test call via the Cloudonix gateway API to target mobile number `+919953569533`.
- Restored and uncommented the Cloudonix HTTP status-callback integration inside `provider.py` to enable status callbacks and call-progression tracking for unanswered/busy/failed calls.
- Created `DograhTelephonyAdapter` implementing the abstract `TelephonyAdapter` interface to make calling gateways provider-swappable.
- Added regression test in `tests/telephony_tests.js` validating the modular adapter boundaries.
- Integrated `DograhTelephonyAdapter` into the Google Apps Script execution flow and deployed changes via Clasp.
- Configured dynamic adapter selection in `Code.js` reading from the Google Sheet configuration.
- Resolved Google Apps Script SyntaxError caused by duplicate class declarations by moving Node test import bindings to the `global` namespace instead of global `var` variables.
- Added the `resetTestCampaignForRetest` utility function to safely reset the dry-run test campaign status to `APPROVED`, clear attempts/logs, and reset queue statuses.
- Attached the processed `AME_Bazaar_AI_Knowledge_Base.md` document UUID to the `startCall` and `agentNode` configuration data of the Workflow ID 1 draft definition in the database.
- Created Postgres database SQL dump, environment settings backups, and workflow JSON schema files to preserve all project data.
- Deployed all backup assets securely to the remote GitHub repository main branch.
- Created `deploy_aws.sh` script to automate AWS Ubuntu EC2 provisioning and database restoration.
- Installed the official AWS CLI V2 for Windows in per-user AppData directory.
- Restored the database backup to the AWS Postgres container after cleaning the default public schema, and verified the successful loading of Workflow #1, draft and published configurations, API keys, and knowledge base document references.
- Created `google-apps-script/UpdateConfig.js` to manage Script Properties backup and switch to the stable AWS URL, and pushed it to the remote script project.
- Implemented real Dograh call status and result polling in `adapters.js` mapping to the `/api/v1/workflow/{workflow_id}/runs/{run_id}` API endpoint.
- Integrated Google Apps Script `LockService` inside `runCampaignBatch` to guarantee concurrency protection and prevent duplicate calls.
- Enforced string type serialization for `phone_number` and integer casting for `workflow_id` to resolve FastAPI HTTP 422 validations.
- Added robust settings parsing for `batch_size` and `max_attempts` with `SpreadsheetApp.flush()` synchronizations.
- Fixed `SETTINGS` loading key normalization to strip whitespaces and ignore casing, resolving default overrides.

### [1.20.0] - 2026-08-08
#### Removed
- Migrated the AME Bazaar AI Video Engine to a dedicated public GitHub repository (`Yashu-maheshwari/ame-bazaar-ai-video-engine`) and deleted `ai_video_engine/` from the main AI OS repository.

### [1.19.0] - 2026-08-08
#### Added
- Implemented `ai_video_engine/ai_instruction_protocol.md` defining the official execution sequence and entry point rules for AI systems.

### [1.18.0] - 2026-08-08
#### Added
- Implemented `ai_video_engine/TEMPLATES/google_flow_standard.md` defining standard Google Flow prompt structures and quality checklists.

### [1.17.0] - 2026-08-08
#### Added
- Implemented `ai_video_engine/ENGINE/context_loader.md` defining token optimization strategies and loading sequences.

### [1.16.0] - 2026-08-08
#### Added
- Created `ai_video_engine/DOCS/project_vision.md` defining the long-term AI-first open-source documentation framework strategy.

### [1.15.0] - 2026-08-08
#### Added
- Implemented `ai_video_engine/KNOWLEDGE/metadata_standard.md` defining the universal frontmatter YAML schema and layout specifications for all knowledge base documents.

### [1.14.0] - 2026-08-08
#### Changed
- Refactored repository architecture by transitioning the AI Video Engine from a prompt collection to a top-level software subsystem under `ai_video_engine/`.
- Moved modular files to their respective subsystem directories: `SYSTEM/`, `ENGINE/`, `KNOWLEDGE/`, and `WORKFLOWS/`.
- Created subsystem `ai_video_engine/README.md` documenting architecture, execution flows, and folder structures.

### [1.13.0] - 2026-08-08
#### Added
- Transitioned AME Bazaar AI Video Engine to a modular architecture under `prompts/marketing/video_engine/`.
- Created separate module files: `system.md`, `operating_rules.md`, `decision_engine.md`, `prompt_compiler.md`, `project_workflow.md`, `git_policy.md`, and `knowledge_schema.md`.
- Removed consolidated `prompts/marketing/video_engine.md` to ensure single responsibility and token optimization.

### [1.12.0] - 2026-08-08
#### Added
- Persisted the AME Bazaar AI Video Engine System Prompt (Version 1.0), Operating Rules, Prompt Compiler, Git Persistence Policy, and Decision Engine specifications under `prompts/marketing/video_engine.md` to establish the cinematic video production guidelines, compilation pipeline, search priority, reference asset policies, git persistence sequence, decision strategy reports, and repository-first policies.

### [1.11.0] - 2026-08-07
#### Added
- Audited the workspace recursively for sensitive `.env` files.
- Verified that all credentials files containing active keys are git-ignored and do not exist on the filesystem.
- Generated `ENVIRONMENT_RECOVERY_REPORT.md` detailing variable mapping.

### [1.10.0] - 2026-08-07
#### Added
- Audited the imported n8n workflow node expressions and credentials dependencies.
- Verified that all environment variables are correctly referenced.
- Generated `VERIFICATION_REPORT.md` confirming credential mapping structure.

### [1.9.0] - 2026-08-07
#### Added
- Audited the local SQLite database (`C:\Users\user\.n8n\database.sqlite`) user table.
- Determined that an existing local owner account (`yashumaheshwari@hotmail.com`) was configured in the database.
- Executed `n8n user-management:reset` to safely wipe owner credentials and trigger the owner setup wizard without deleting workflows, credentials, or execution history.
- Restarted the local n8n instance in the background.

### [1.8.0] - 2026-08-07
#### Added
- Restored `n8n/workflows/social-media-automation.json` and `.env.example` in the workspace root.
- Verified local n8n command environment.
- Started local n8n server process and successfully imported the workflow via CLI.
- Conducted environment audits and generated `READINESS_REPORT.md`.

### [1.7.0] - 2026-08-07
#### Added
- Cloned and analyzed the `Yashu-maheshwari/ame-bazaar-ai-agent` repository.
- Generated repository documentation in the workspace root:
  - `REPOSITORY_SUMMARY.md`
  - `ARCHITECTURE.md`
  - `EXECUTION_FLOW.md`
  - `DEPENDENCY_GRAPH.md`
  - `IMPLEMENTATION_STATUS.md`

### [1.6.0] - 2026-07-22
#### Added
- Configured default production-ready cinematic background video mappings (`https://assets.mixkit.co/videos/preview/mixkit-fashion-woman-with-silver-dress-in-a-studio-setting-40292-large.mp4`) to display automatically if no user assets are configured.
- Set high-definition fallback poster and static background assets.
#### Changed
- Enhanced rendering fallbacks inside the unified hero template.

### [1.5.0] - 2026-07-22
#### Added
- Integrated dynamic Hero Video Management settings inside the existing **Homepage Media Manager** admin dashboard.
- Configured settings for desktop and mobile videos (WebM + MP4), poster images, fallbacks, headlines, labels, and CTAs.
#### Changed
- Refactored `components/hero/hero.php` to display single dynamic campaign content with automatic split-sentence formatting.
- Integrated progressive rendering fallbacks to ensure hero content is never blank.

### [1.3.0] - 2026-07-14
#### Added
- Separated the AI OS and Website code into distinct repositories: `ame-bazaar-ai-os` (Master AI OS) and `ame-bazaar-theme` (Website).
- Created `PROJECT_INDEX.md` and `AI_BOOTSTRAP.md` to establish project registries and operational rules.
- Created `projects/` structure for sub-agent development workspace segregation.
- Relocated startup scripts under the root `startup/` directory.
- Relocated operational manuals from `wordpress/` directly to `docs/`.

### [1.2.1] - 2026-07-14
#### Changed
- Added port 5678 socket check to `Start n8n.bat` to detect and reuse existing running instances of n8n.
- Added tasklist check to `Start Cloudflared.bat` to detect and reuse running instances of cloudflared.exe.
- Prevented creation of duplicate processes and port collision errors.

### [1.2.0] - 2026-07-14
#### Added
- Created modular startup scripts `scripts/startup/Start n8n.bat` and `scripts/startup/Start Cloudflared.bat`.
#### Changed
- Refactored master script `scripts/startup/Start AME Bazaar AI.bat` to act as a lightweight orchestrator that verifies Docker, spawns individual startup scripts in separate windows, and opens the browser.
- Removed complex health checks, loops, polling, and PowerShell socket checks to improve startup simplicity and reliability.

### [1.1.0] - 2026-07-14
#### Added
- Created desktop launcher script: `scripts/startup/Create Desktop Shortcut.bat`.
- Detects the current Windows user's Desktop folder dynamically and creates/updates a portable shortcut named "🚀 Start AME Bazaar AI" pointing to the startup script.
- Configured to run cleanly without requiring admin privileges.
#### Changed
- Refined native n8n startup command to use `start "n8n" cmd /k` for enhanced startup execution reliability and direct error feedback.

### [1.0.0] - 2026-07-14
#### Added
- Created production-ready startup system script: `scripts/startup/Start AME Bazaar AI.bat`.
- Added configuration templates: `config/local.env.example` and dynamic runtime environment `config/runtime.env`.
- Configured git-ignore rules for `local.env` and `runtime.env` files.
- Formulated custom health checking system structure with folder `scripts/checks/`.
- Configured complete start-to-finish platform status output summary.
- Created project management foundation docs inside `docs/`.
- Established new directory structures `/workflows`, `/prompts`, `/memory`, `/scripts`, `/backups` with `.gitkeep` placeholders.
- Initialized local state databases (`/memory/`) for business config, products, customers, campaigns, settings, and agent configurations.
- Created root-level playbooks: `START_HERE.md` (onboarding), `SETUP.md` (environment config), and `RECOVERY.md` (disaster recovery playbook).
- Configured local agent task execution rules inside `.agents/AGENTS.md`.
