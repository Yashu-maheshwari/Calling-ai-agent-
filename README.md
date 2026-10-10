# AME Bazaar AI Calling Agent Platform

> **Owner-friendly project memory:** This README is written so that even if the project is opened years later, a non-technical person can understand what we built, why we built it, what is working, and what still needs to be done.

---

## 1. What are we building?

We are building an **AI phone-calling system for AME Bazaar**.

The goal is simple:

1. Keep our customer list in Google Sheets.
2. Select a campaign, for example the AME Bazaar 10th-anniversary thank-you campaign.
3. Google Apps Script manages the calling queue.
4. Dograh is the AI voice agent that actually talks to the customer.
5. A legitimate telephony provider will connect the AI conversation to the customer's real mobile phone.
6. The result of every call is recorded so we know what happened.

### In one sentence

**Google Apps Script decides who to call → Dograh handles the AI conversation → a telephony provider connects the phone call → the customer talks to AME Bazaar's AI agent.**

---

## 2. The whole system in simple language

Think of the project like a company:

| Part | Simple meaning |
|---|---|
| Google Sheets | Customer register + campaign control room |
| Google Apps Script | Campaign manager |
| CALL_QUEUE | Waiting line of customers who need calls |
| CALL_LOG | History of what happened to each call |
| Dograh | AI calling employee/brain |
| AWS | The online computer where Dograh runs |
| voice-api.amebazaar.in | Address through which Apps Script can talk to Dograh |
| Dograh dashboard | Control panel where we manage/test the AI agent |
| Telephony provider | The telephone network/bridge that puts the AI onto a real phone call |
| Hostinger/domain | Website/domain infrastructure; it is not the AI calling engine |

---

## 3. The architecture

The intended final flow is:

    AME BAZAAR
         |
         v
    Google Sheets
         |
         v
    Google Apps Script
    "Campaign Manager"
         |
         | API request
         v
    AWS / Dograh
    "AI Voice Agent"
         |
         | voice connection
         v
    TELEPHONY PROVIDER
    "Phone Network"
         |
         v
    Customer Phone
         |
         v
    AI CONVERSATION

### Important

**Telephony is currently NOT connected.**

This is the current status.

We previously used Exotel during development, but the project is **not continuing with Exotel**. Do not assume Exotel is active just because old code/config/history may mention it.

The next major implementation step is to connect a suitable legitimate telephony provider to the existing Dograh + Google Apps Script architecture.

---

## 4. What Google Apps Script does

Google Apps Script is our **campaign manager**.

It does NOT need to be the AI voice itself.

Its job is to:

- read customer/campaign information;
- check eligibility and safety gates;
- create/process the calling queue;
- process calls in batches;
- send the call request to the voice/telephony layer;
- record success/failure information;
- support retries and campaign control.

The current system uses a batch-size setting. The safe default is 10, meaning one campaign run can process up to 10 eligible queue rows.

### Important

Adding 6,000 customers to a Sheet does **not** by itself mean that 6,000 calls should immediately start.

The queue must be correctly populated and a controlled batch process/trigger must run.

---

## 5. Google Sheets structure

The main spreadsheet is:

**AME Bazaar Outbound Calling Campaign Manager**

Important sheets:

### CUSTOMERS

This is the customer database.

It contains customer information and safety/eligibility information such as:

- customer ID
- name
- phone
- consent status
- active status
- opt-out status
- validation status

### CAMPAIGNS

This contains the calling campaigns.

Example:

**AME Bazaar 10th Anniversary Thank-You Campaign**

A campaign should be properly approved/running before outbound processing.

### CALL_QUEUE

This is the **waiting line**.

Example:

    C-001 → PENDING
    C-002 → PENDING
    C-003 → PENDING

The calling engine takes eligible pending customers from this queue.

### CALL_LOG

This is the **history**.

It records what happened after a call attempt, such as success/failure and other call information.

---

## 6. What Dograh does

Dograh is the **actual AI voice-agent platform**.

Our existing Dograh agent is:

**AME Bazaar Customer Festival Greeting & Support - outbound**

Agent/workflow ID:

**1**

This is where the conversational AI lives.

The AI is responsible for the actual conversation:

    Customer speaks
          ↓
    Dograh/AI understands
          ↓
    AI decides what to say
          ↓
    AI generates voice response
          ↓
    Customer hears the response

The customer should be able to speak naturally rather than only pressing buttons.

---

## 7. What AWS does

AWS is simply the **online computer/server** where our Dograh installation is running.

It is not the customer database and it is not the telecom company.

Current known AWS Dograh API endpoint:

**https://voice-api.amebazaar.in**

The Dograh dashboard is currently accessed securely through an SSH tunnel on the development laptop:

**http://localhost:3010**

### Why localhost?

The Dograh UI port is intentionally not exposed publicly. The SSH tunnel securely forwards the AWS Dograh UI to the local browser.

---

## 8. What Hostinger/domain does

AME Bazaar's website/domain infrastructure is separate from the AI calling engine.

Do NOT think:

**Hostinger = Dograh**

That is incorrect.

The calling system runs through the AWS/Dograh infrastructure.

The domain/API address provides a stable internet-facing address for the API layer.

---

## 9. What telephony means

This is the most important missing part right now.

**Telephony = the service that actually connects our AI to a real telephone number.**

Dograh can be the AI brain, but a real mobile phone call still needs a legitimate telecom/CPaaS route.

The final call path should become:

    Google Apps Script
            ↓
    Dograh / AI
            ↓
    Telephony Provider
            ↓
    Customer's mobile

### Current status

**TELEPHONY: NOT CONNECTED**

We are going to connect this next.

Do not rebuild the entire project just because the telephony provider changes. The goal is to keep the existing Google Apps Script + Google Sheets + Dograh architecture and replace/add only the appropriate telephony layer.

---

## 10. Exotel history

Exotel was previously connected during development.

We are **not continuing with Exotel**.

Important operational rule:

> **Do not treat old Exotel configuration as the current production telephony provider.**

Old code/config/documentation may still contain references because they are part of the development history.

Before using any old provider configuration, verify the current provider decision and current credentials/configuration.

---

## 11. How a real campaign should eventually work

Example: AME Bazaar 10th Anniversary campaign.

### Step 1 — Customer data

Eligible customers exist in CUSTOMERS.

### Step 2 — Campaign

We create/approve the anniversary campaign.

### Step 3 — Queue

Eligible customers are placed into CALL_QUEUE.

### Step 4 — Batch

The campaign manager takes a controlled number of customers.

Current safe batch setting:

**10**

### Step 5 — Call request

The system sends the call request through the configured voice/telephony integration.

### Step 6 — AI conversation

Dograh handles the actual conversation.

### Step 7 — Result

The result is recorded in the calling system.

### Step 8 — Next batch

After the system is verified and the scheduling/trigger mechanism is configured, the next batch can be processed.

---

## 12. Safety rules

This project must never be treated as a system where we simply paste thousands of numbers and press a button.

Important safety controls include:

- consent/eligibility checks;
- opt-out handling;
- active customer checks;
- campaign approval;
- dry-run testing;
- controlled batch sizes;
- staged rollout;
- call logging;
- provider/KYC/regulatory verification.

### Dry Run

The project has a dry-run mode.

When dry run is enabled, the system can test queue/campaign logic without placing a real phone call.

**Do not disable dry run for a mass campaign just to see whether something works.**

First prove the complete path with a controlled test.

---

## 13. Our testing philosophy

Always test in this order:

    1 customer
       ↓
    AI conversation works
       ↓
    1 real phone call
       ↓
    5 calls
       ↓
    20 calls
       ↓
    100 calls
       ↓
    larger controlled batches

Never jump directly from development to thousands of calls.

---

## 14. Current project status

### WORKING / EXISTING

- Google Apps Script calling campaign manager
- Google Sheets campaign/customer/queue structure
- Customer eligibility and safety gates
- Campaign management
- Queue processing
- Batch processing
- Call logging structure
- Existing AWS Dograh deployment
- Existing Dograh AI agent
- Dograh dashboard access through secure tunnel
- GitHub repository as the source of truth

### NOT CURRENTLY CONNECTED

- **Telephony provider for real outbound phone calls**

### NOT THE CURRENT PROVIDER

- **Exotel**

### NEXT MAJOR TASK

**Connect a suitable legitimate telephony provider to the existing Dograh + Google Apps Script system and perform one controlled real test call.**

---

## 15. Current Dograh test

Before connecting a new telephony provider, we can test the AI agent itself.

The purpose is to prove:

> **Can I talk to the AME Bazaar AI agent and does it understand/respond correctly?**

The current Dograh dashboard contains:

**AME Bazaar Customer Festival Greeting & Support - outbound**

Use the Dograh test/web-call capability if available.

The goal is:

    Laptop microphone
          ↓
       Dograh AI
          ↓
    Laptop speaker

After the AI conversation is verified, we move to the real phone layer.

---

## 16. If you come back after 10 years

If you are the owner and have forgotten everything, do this:

### Step 1
Read this README completely.

### Step 2
Check the current Git branch and latest commit.

### Step 3
Read the current-status documentation under /docs.

### Step 4
Check whether a telephony provider is currently connected.

### Step 5
Open the Google Apps Script project and check the current deployment/configuration.

### Step 6
Open Dograh and check the current AME Bazaar agent.

### Step 7
Do a dry-run before changing anything.

### Step 8
Never start a mass calling campaign before verifying:

- customer eligibility;
- consent/opt-out handling;
- campaign status;
- telephony provider status;
- provider/KYC/regulatory requirements;
- AI conversation quality.

---

## 17. Rules for future developers and AI agents

### Rule 1 — GitHub is the source of truth

Do not make important changes only on one laptop.

Commit important changes to GitHub.

### Rule 2 — Do not rebuild unnecessarily

If the telephony provider changes, do not rebuild Google Apps Script, Google Sheets, and Dograh from zero.

First identify exactly which integration layer needs changing.

### Rule 3 — Do not break the customer database

Never casually change spreadsheet columns, IDs, queue states, or campaign identifiers.

### Rule 4 — Do not expose secrets

API keys, passwords, tokens, AWS private keys, provider credentials and other secrets must never be committed to GitHub.

### Rule 5 — Test before live calling

Use dry-run and controlled testing.

### Rule 6 — One major change at a time

After each infrastructure change:

1. test;
2. verify;
3. document;
4. commit.

### Rule 7 — Documentation is part of the system

When an important architecture decision changes, update the documentation so the next person does not have to rediscover the history.

---

## 18. Simple glossary

**Google Apps Script**  
Google's cloud scripting system. We use it as our campaign manager.

**Google Sheet**  
Our easy-to-understand customer/campaign database and control panel.

**AWS**  
A rented online computer/server.

**Dograh**  
The platform hosting/running our AI voice agent.

**AI Agent**  
The software that actually talks to the customer.

**API**  
A controlled way for two systems to communicate.

**Queue**  
A waiting list of customers who need to be processed.

**Batch**  
A small group processed at one time.

**Telephony**  
The telephone network/service that connects the AI to a real phone.

**Provider / CPaaS**  
The company/service providing that telephony connection.

**Dry Run**  
Practice mode where the system tests its logic without making real calls.

**Campaign**  
A defined calling purpose, audience and message.

---

## 19. The most important thing to remember

This project is **not one piece of software**.

It is a system made from several pieces:

    GOOGLE SHEETS
          +
    GOOGLE APPS SCRIPT
          +
    DOGRAH / AI
          +
    AWS
          +
    TELEPHONY PROVIDER
          =
    AME BAZAAR AI CALLING SYSTEM

Today, the first four parts exist.

**The telephony provider is the major missing connection.**

That is the next implementation task.

---

## 20. Detailed Dograh + AWS + Cost Guide

For the deeper operational history and owner guide, read:

**docs/DOGRAH_AWS_AND_COST_GUIDE.md**

It covers:

- exactly how Google Apps Script connects to Dograh;
- current Dograh version and API endpoint;
- the Dograh agent/workflow;
- AWS EC2 and security-group architecture;
- why the dashboard uses localhost:3010;
- how the SSH tunnel works;
- historical Exotel configuration;
- how the future telephony provider fits in;
- how to host Dograh locally;
- how to migrate from AWS to local safely;
- possible AWS, AI, storage and telephony costs;
- cost-cutting strategy;
- STOP vs TERMINATE on AWS;
- AWS billing protection;
- common future failure points;
- production vs local-hosting decisions.

This file is the deeper technical memory. The README remains the simple owner-level map.

---

## 21. Project Repository

GitHub source of truth:

https://github.com/Yashu-maheshwari/Calling-ai-agent-

Before making major changes, read this README and the relevant documentation under /docs.

---

## Owner handover guide

If you return to this project after a long break, start with **[docs/OWNER_HANDOVER_GUIDE.md](docs/OWNER_HANDOVER_GUIDE.md)**. It explains the GAS functions, spreadsheet tabs, customer upload/validation flow, campaign queue, scheduler, dry-run/live-call distinction, pacing controls, safety gates, and what still needs live-deployment verification.

