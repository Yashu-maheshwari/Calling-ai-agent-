# AME Bazaar AI Calling Agent Platform

This repository is the single, portable source of truth for the AME Bazaar AI Calling platform. It provides the automation, configuration, database seeds, and Google Apps Script integration to reproduce the entire outbound voice campaign environment with minimal manual setup.

---

## Repository Structure

* `/config`: Custom workflow definitions and environment variable templates.
* `/database`: Initial database seeding scripts to bootstrap configurations and workflow definitions.
* `/integration`: Scripts and templates for Google Sheets & Google Apps Script integration.
* `/setup`: Setup, start, stop, and health-checking scripts for Windows deployment.
* `/docs`: Permanent platform documentation and architectural specifications.
* `AGENTS.md`: Mandatory instructions handbook for future AI coding agents.

---

## Getting Started (Prerequisites)
1. Ensure Git and Docker Desktop are installed on your Windows machine.
2. Clone this repository:
   ```bash
   git clone https://github.com/Yashu-maheshwari/Calling-ai-agent-.git
   ```
3. Run the Windows setup script to configure directories and environment variables:
   ```powershell
   powershell -ExecutionPolicy Bypass -File setup/setup-windows.ps1
   ```
