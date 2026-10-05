# Dograh + AWS + Telephony: Owner Operations Guide

> This document explains the existing AME Bazaar calling infrastructure in simple language. It is intentionally written for the business owner, not only for developers.

## 1. Current architecture

The project has three different jobs:

1. Google Apps Script + Google Sheets = campaign manager.
2. Dograh on AWS = AI voice conversation engine.
3. Telephony provider = real telephone network connection.

Current target:

    Google Sheet
        ↓
    Google Apps Script
        ↓
    Dograh API on AWS
        ↓
    Telephony provider
        ↓
    Customer phone

### Current status

- Google Apps Script: EXISTING
- Google Sheets: EXISTING
- Dograh: EXISTING
- AWS Dograh server: EXISTING
- Telephony provider: NOT CURRENTLY CONNECTED
- Exotel: OLD/HISTORICAL — NOT OUR CURRENT PROVIDER

---

## 2. What we built inside Dograh

Our existing Dograh agent is:

**AME Bazaar Customer Festival Greeting & Support - outbound**

Agent/workflow ID:

**1**

The intended conversation is an AME Bazaar customer greeting/support call, including the 10th-anniversary thank-you use case.

The agent was configured with:

- AME Bazaar identity
- Hinglish voice
- outbound workflow
- dynamic greeting support
- maximum call-duration control
- instructions not to invent prices, stock, timings or offers
- graceful call termination

The agent is the conversation brain. It is not the telephone carrier.

---

## 3. Dograh version and API

The AWS Dograh health endpoint was previously verified as:

**https://voice-api.amebazaar.in/api/v1/health**

Known verified deployment information:

- Dograh version: **1.45.0**
- deployment mode: **OSS**
- backend API endpoint: **https://voice-api.amebazaar.in**
- turn_enabled: **false**
- force_turn_relay: **false**

The Google Apps Script calling adapter sends the outbound initiation request to:

**POST https://voice-api.amebazaar.in/api/v1/telephony/initiate-call**

The request contains the Dograh workflow ID and the customer's phone number.

Do not put API keys or other secrets into this document.

---

## 4. How Google Apps Script talks to Dograh

Think of this as a manager sending an instruction to an employee.

Google Apps Script says:

"Dograh, use workflow 1 and start the call for this customer."

Dograh receives the request and hands the conversation to its AI/voice pipeline.

The important separation is:

**GAS does not become the AI.**

**Dograh does not decide the whole customer campaign.**

Each system has one clear responsibility.

---

## 5. What happens during an actual call

Once a legitimate telephony provider is connected, the intended flow is:

    1. GAS selects an eligible customer.
    2. GAS sends the call request to Dograh.
    3. Dograh starts the outbound voice workflow.
    4. Telephony provider connects the customer phone.
    5. Customer speaks.
    6. Customer audio reaches Dograh.
    7. AI understands the customer.
    8. AI generates a response.
    9. Dograh sends voice back through telephony.
    10. Customer hears the AI.
    11. The call ends.
    12. The result is recorded.

This is why there are separate costs and failure points.

---

## 6. Historical Exotel connection

During development, Dograh had an Exotel configuration.

Historical information:

- provider: Exotel
- Dograh configuration ID: 2
- historical account identifier: amebazaar1
- historical caller ID: 08047362447

These are historical values. Do not assume they are currently active.

We have decided not to continue with Exotel.

Do not reactivate old Exotel credentials just because old code or documentation contains them.

---

## 7. Why changing telephony should not require rebuilding everything

The architecture intentionally separates campaign management from AI from telephony.

When we choose a new telephony provider, ideally we change:

- Dograh telephony configuration;
- provider credentials;
- caller ID/number configuration;
- possibly the small provider adapter in the integration layer;
- provider-specific webhook/streaming configuration.

We should NOT automatically rebuild:

- customer database;
- campaign structure;
- CALL_QUEUE;
- CALL_LOG;
- consent/opt-out logic;
- the whole Google Apps Script;
- the Dograh agent itself.

First identify exactly what the new provider supports.

Dograh has a provider-specific telephony architecture, so provider changes can be isolated to the telephony layer.

---

## 8. AWS: what exactly is running

AWS is the remote computer where our Dograh installation lives.

Known current AWS information:

- EC2 instance: **i-0769d2d9496845fcf**
- region: **us-east-1**
- security group: **sg-064d731d8a2934308**
- instance state was verified as **running**
- SSH key name: **dograh-voice-key**

The AWS server hosts the Dograh containers and supporting services.

The Dograh stack includes the application, database/cache services and audio/object-storage components required by the OSS deployment.

---

## 9. Dograh ports in simple language

### Port 3010

Dograh web dashboard.

We deliberately do not expose this publicly.

On the development laptop we access it through an SSH tunnel:

    AWS Dograh 3010
          ↓
    SSH tunnel
          ↓
    laptop localhost:3010

Then the browser opens:

**http://localhost:3010**

### Port 8000

Dograh API.

This is the API side used by integrations and the voice system.

### HTTPS / reverse proxy

For a production public deployment, Dograh can sit behind HTTPS/reverse-proxy infrastructure.

### TURN/media ports

Some WebRTC/media scenarios may require TURN ports. Do not open them blindly. Only expose what the chosen deployment/telephony path actually requires.

---

## 10. Why the Dograh dashboard was not opening

The dashboard was healthy but port 3010 was not publicly reachable.

The AWS security group only allowed specific IPs.

Our development laptop's public IP changed, so SSH port 22 timed out.

We temporarily added the current laptop IP to port 22 and then created an SSH tunnel to localhost:3010.

This made:

**http://localhost:3010**

work on the laptop.

### Important security lesson

Never solve this by opening SSH to the whole internet just for convenience.

Prefer a narrow /32 source-IP rule, VPN/SSM where appropriate, or another controlled administration method.

---

## 11. Local Dograh hosting in the future

Dograh is open source and can be self-hosted locally.

The official Dograh project provides a Docker-based local setup and uses:

**http://localhost:3010**

for the local dashboard.

A future local setup can therefore be:

    Windows/Linux computer
          ↓
        Docker
          ↓
       Dograh
          ↓
    localhost:3010

The official project recommends its setup scripts rather than treating a fresh docker-compose file as a complete configuration.

### Important distinction

Local hosting is excellent for development and testing.

It does NOT automatically mean that a customer on the internet can reach the local machine.

For real telephone calling, the telephony provider must be able to reach the required Dograh endpoints/media WebSocket.

Therefore production local hosting may additionally need a secure public HTTPS/WSS route, such as an appropriate Cloudflare tunnel/reverse proxy, or a public server.

Do not expose Dograh ports directly to the internet without understanding the security and media requirements.

---

## 12. Can we move AWS Dograh to our laptop?

Yes, but do not delete AWS first.

Safe migration sequence:

    AWS Dograh
         ↓
    backup/export
         ↓
    local Docker Dograh
         ↓
    restore/configure
         ↓
    test AI
         ↓
    test telephony
         ↓
    verify logs/data
         ↓
    only then decide whether AWS is still needed

AWS should remain as the fallback until the local deployment is proven.

---

## 13. What can cost money?

The calling platform has several possible cost buckets.

### A. AWS

Possible charges include:

- EC2 compute while the server is running
- EBS disk/storage
- public IPv4 address
- snapshots/backups
- data transfer
- CloudWatch or other AWS services if enabled/used

AWS pricing is usage-based, so the exact monthly bill depends on the instance type, storage size, traffic and other enabled services.

### B. Telephony

This is normally the major variable cost when making real phone calls.

Possible charges:

- outbound call minutes
- phone number rental
- connection/setup charges
- recording/storage
- SMS if used
- provider-specific AI/streaming fees

The exact price depends on the provider and Indian telecom route.

### C. AI

Depending on the Dograh configuration, AI usage can involve:

- speech-to-text
- language model/LLM
- text-to-speech
- voice model
- embeddings/knowledge-base services if used

Dograh itself is open-source/self-hostable, but that does not make external AI model or telecom usage automatically free.

### D. Storage

Possible costs:

- call recordings
- transcripts
- object storage
- backups
- database disk

---

## 14. How to reduce cost

The cheapest architecture is not necessarily the one with the cheapest headline price.

We should optimize the whole call.

### Cost-cutting rule 1

Use self-hosted Dograh where practical.

This avoids paying a separate per-minute Dograh SaaS platform fee, but we still pay for the underlying AI/telephony infrastructure.

### Cost-cutting rule 2

Keep calls short and purposeful.

A 60-second useful conversation is usually cheaper than a 5-minute conversation.

### Cost-cutting rule 3

Do not use expensive AI models when a cheaper model is good enough.

First test quality, then optimize model choice.

### Cost-cutting rule 4

Do not generate unnecessarily long AI responses.

Short, natural Hinglish responses reduce voice/model usage.

### Cost-cutting rule 5

Do not record everything forever.

Define a retention policy for recordings/transcripts if business requirements allow it.

### Cost-cutting rule 6

Batch safely.

A smaller batch reduces the chance of thousands of accidental calls and wasted telecom charges.

### Cost-cutting rule 7

Do not pay for infrastructure that is not needed.

Remove unused AWS resources and old phone-number rentals.

### Cost-cutting rule 8

Measure the complete cost per successful conversation.

The number we ultimately care about is:

**total campaign cost ÷ successful useful conversations**

—not just AI cost per minute.

---

## 15. How to stop AWS charges when we are not using it

There are two very different actions.

### Option A — STOP the EC2 instance

This stops most EC2 compute usage while the instance is stopped.

But it does not mean the AWS bill becomes exactly zero.

EBS storage can continue to incur charges while the volume exists.

Public IPv4 addresses can also have charges depending on the account/resource/free-tier situation.

Backups/snapshots and other resources can also continue to cost money.

So:

**STOP = save compute cost, not guaranteed zero AWS bill.**

### Option B — TERMINATE the EC2 instance

Termination removes the server.

If the attached EBS volume is configured for deletion on termination, the data can also be deleted.

Therefore:

**TERMINATE = potentially stop the instance cost completely, but it is destructive unless we have verified backups and intentionally want to remove the server.**

Never terminate our current Dograh server just to save a small monthly amount without a backup and migration plan.

---

## 16. Best cost-saving strategy for AME Bazaar right now

We are still developing and testing.

### During development

- Keep AWS Dograh available when actively testing.
- Stop the EC2 instance when we are finished for the day if the application does not need to remain online.
- Keep the EBS volume because it contains the installation/data.
- Check whether any public IPv4 or other resources remain billable.
- Avoid unnecessary extra AWS services.
- Use the local Dograh installation for development when ready.

### During production

If we need calls throughout the day:

- keep the production server running;
- choose an appropriate low-cost instance;
- monitor CPU/RAM;
- optimize AI providers;
- optimize telephony pricing;
- keep only required storage and backups.

---

## 17. AWS cost safety checklist

Before stopping/terminating anything, check:

- EC2 instance
- EBS volumes
- snapshots
- public IPv4 addresses
- Elastic IPs
- NAT gateways
- load balancers
- CloudWatch logs/alarms
- S3 buckets
- other running resources

### Important warning

Do not create a NAT Gateway just because it sounds like a networking solution.

NAT Gateways have their own hourly and data-processing charges and can be surprisingly expensive for a small project.

---

## 18. Billing protection

The AWS account should have a billing budget/alarm configured.

Recommended practice:

- small monthly AWS budget;
- billing alerts;
- check Cost Explorer periodically;
- investigate any unexpected service before paying/recharging;
- do not assume a small server means a zero bill.

---

## 19. What can break in the future?

### Problem 1 — AWS IP changes

If the instance uses a normal public IP, it can change after a stop/start.

Solution: use a stable DNS/public endpoint and update DNS/configuration when necessary; consider a stable static IP only when its cost/benefit is justified.

### Problem 2 — ISP IP changes

Our SSH firewall used specific /32 IPs.

If the home/office ISP changes IP, SSH can stop working.

Solution: update the narrow security-group rule or use a more stable administration method such as SSM/VPN.

### Problem 3 — Docker/container failure

Dograh may stop or a container may become unhealthy.

Solution: health checks, logs and restart policy.

### Problem 4 — AI provider/API failure

STT, LLM or TTS provider can fail or hit limits.

Solution: monitor errors and have a fallback plan where economically sensible.

### Problem 5 — Telephony provider failure

Calls may fail even if Dograh is healthy.

Solution: test the telephony layer independently and maintain clear provider status.

### Problem 6 — Public webhook/WSS problem

The provider may not be able to reach Dograh's public callback/media endpoint.

Solution: valid HTTPS/WSS endpoint, correct DNS, reverse proxy/tunnel, firewall and provider configuration.

### Problem 7 — Credentials expire/change

Provider API keys, tokens or AWS credentials can become invalid.

Solution: store secrets outside Git and document where configuration lives without writing the secret itself into GitHub.

### Problem 8 — Customer data problem

Bad numbers, duplicate records or missing consent can cause failures or compliance issues.

Solution: keep the eligibility/validation layer before the call queue.

---

## 20. Local hosting vs AWS

| Question | Local laptop | AWS |
|---|---|---|
| Development | Excellent | Good |
| Cost when powered off | Usually zero server cost | EBS/other resources can still cost |
| 24/7 availability | Depends on laptop/internet | Designed for this |
| Internet reachability | Needs secure public route | Easier |
| Power/internet dependency | High | Lower |
| Production reliability | Not ideal by itself | Better |
| AI testing | Excellent | Excellent |
| Easy browser test | Yes | Yes, through tunnel/public UI |
| Real telephony | Needs public endpoint | Easier |

Recommended architecture:

**Development: local Dograh**

**Production: AWS/VPS or another always-on server**

Do not move production to a laptop just to save server cost until uptime, internet, security and public media routing are solved.

---

## 21. Current AWS shutdown rule

If we are only doing development/testing and there is no active campaign:

It is reasonable to STOP the EC2 instance after backing up/confirming data.

Before stopping:

1. Confirm no campaign is running.
2. Confirm no live call is running.
3. Confirm data/DB backup exists.
4. Stop the instance.
5. Check the AWS billing dashboard for remaining resources.

Before starting again:

1. Start EC2.
2. Wait for health.
3. Verify API.
4. Verify Dograh dashboard.
5. Verify telephony configuration.
6. Only then test a call.

---

## 22. What NOT to do

- Do not terminate the AWS instance casually.
- Do not delete EBS volumes without a backup.
- Do not open SSH to the entire internet.
- Do not expose Dograh dashboard publicly without protection.
- Do not put API keys in GitHub.
- Do not assume self-hosted means zero cost.
- Do not assume AI model usage is free.
- Do not assume telephony is free.
- Do not start a 6,000-customer campaign before a controlled test.
- Do not reactivate Exotel just because old configuration remains in the project.
- Do not rebuild the whole platform when only the telephony provider changes.

---

## 23. Owner's mental model

Remember these five sentences:

1. **Google Sheets stores and controls the campaign.**
2. **Google Apps Script manages the calling queue.**
3. **Dograh is the AI that talks.**
4. **AWS is the computer where Dograh runs.**
5. **Telephony is the missing bridge to the customer's real phone.**

That is the whole project.

---

## 24. Current next steps

### Phase 1 — AI test

Test the existing Dograh agent from the browser.

### Phase 2 — Telephony research

Choose a legitimate provider suitable for the Indian outbound use case.

### Phase 3 — Provider integration

Connect that provider to Dograh.

### Phase 4 — One real test call

Call only an authorized test number.

### Phase 5 — GAS integration

Verify:

    Google Apps Script
        ↓
    Dograh
        ↓
    Telephony
        ↓
    Test phone

### Phase 6 — Small pilot

1 → 5 → 20 → 100.

### Phase 7 — Production

Only after technical, cost and compliance checks pass.

---

## Source notes

Dograh's public project documentation confirms that the OSS platform is self-hostable, supports local Docker setup, uses port 3010 for the local dashboard, supports multiple telephony providers, and separates workflows/runs/telephony.

AWS pricing changes over time. Always verify the current AWS bill and pricing page before making a cost decision.

For the live AME Bazaar configuration, trust the repository's deployment documentation, the AWS account, and the running server—not old screenshots or old provider credentials.
