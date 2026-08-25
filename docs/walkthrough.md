# Walkthrough - AWS Migration Preparation

All code, configurations, database backups, and AWS deployment automation scripts have been successfully pushed to the remote repository. The project is now 100% independent of your local machine.

---

## Changes Implemented

1. **[`NEW` deploy_aws.sh](file:///D:/Projects/Calling-ai-agent-/deploy_aws.sh)**:
   Added an automated shell script to bootstrap a fresh Ubuntu server on AWS EC2, provision swap memory, deploy the Docker stack, auto-generate secure passwords, and restore the Postgres database dump.
2. **`docs/CHANGELOG.md`**: Updated changes ledger.
3. **`docs/CURRENT_STATUS.md`**: Checked off migration milestones.

---

## AWS Deployment Walkthrough

To launch the voice agent on AWS:

1. **Launch a t2.micro or t3.micro EC2 Instance** on AWS using the standard `Ubuntu Server 24.04 LTS` image.
2. **Connect via SSH** to your new instance:
   ```bash
   ssh -i "your-key.pem" ubuntu@your-aws-instance-ip
   ```
3. **Clone and Run the Bootstrapper**:
   Run these three commands to clone and trigger the automation script:
   ```bash
   git clone https://github.com/Yashu-maheshwari/Calling-ai-agent-.git calling-agent
   cd calling-agent
   chmod +x deploy_aws.sh
   ./deploy_aws.sh
   ```
   *The script will automatically allocate 3GB of SWAP memory (critical for Free Tier stability), install Docker, generate secure credentials, start the containers, and restore the campaign databases.*
