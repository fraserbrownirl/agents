# Security Incident Response Runbook

Template for responding to security incidents in Local Pulse.

---

## Incident Classification

### Severity Levels

| Level | Description | Response Time | Examples |
|-------|-------------|---------------|----------|
| **P1 - Critical** | Active breach, data exposure | Immediate (15 min) | Secret leaked, RCE detected |
| **P2 - High** | Exploitable vulnerability in prod | 4 hours | CRITICAL CVE, auth bypass |
| **P3 - Medium** | Vulnerability requires action | 24 hours | HIGH CVE, config issue |
| **P4 - Low** | Minor issue, no immediate risk | 1 week | LOW CVE, best practice |

---

## Incident Response Phases

### Phase 1: Detection & Triage (0-15 minutes)

#### 1.1 Identify the Incident

- [ ] What triggered the alert? (Gitleaks, Trivy, Sentry, manual report)
- [ ] What is affected? (Service, data, users)
- [ ] Is there active exploitation?
- [ ] Assign severity level (P1-P4)

#### 1.2 Assemble Response Team

| Role | Responsibility | Contact |
|------|----------------|---------|
| Incident Lead | Coordinates response, decisions | @team-lead |
| Technical Lead | Investigates, implements fixes | @senior-dev |
| Communications | Updates stakeholders | @product |

#### 1.3 Initial Containment

```bash
# If secret exposed - rotate immediately
gcloud secrets versions add <SECRET_NAME> --data-file=- <<< "new-secret-value"

# If container compromised - restart service
gcloud run services update <SERVICE> --region=europe-west1 --no-traffic

# If active attack - block at load balancer
gcloud compute security-policies rules create 1000 \
  --security-policy=<POLICY> \
  --src-ip-ranges=<ATTACKER_IP> \
  --action=deny-403
```

---

### Phase 2: Investigation (15 min - 4 hours)

#### 2.1 Gather Evidence

```bash
# Cloud Run logs
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=<SERVICE>" \
  --project=localpulse-469114 \
  --limit=1000 \
  --format=json > incident-logs.json

# Check for unusual network activity
gcloud logging read "resource.type=cloud_run_revision AND httpRequest.remoteIp!=<KNOWN_IPS>" \
  --project=localpulse-469114

# Secret access logs
gcloud logging read "protoPayload.serviceName=secretmanager.googleapis.com" \
  --project=localpulse-469114
```

#### 2.2 Determine Scope

- [ ] What data was accessed?
- [ ] What systems were affected?
- [ ] How long was the exposure?
- [ ] How many users impacted?

#### 2.3 Root Cause Analysis

| Question | Answer |
|----------|--------|
| What vulnerability was exploited? | |
| How did attacker gain access? | |
| What containment measures failed? | |
| Was this preventable? | |

---

### Phase 3: Containment & Eradication (1-24 hours)

#### 3.1 Stop the Bleeding

**Secret Exposure:**
```bash
# 1. Rotate the secret
gcloud secrets versions add SUPABASE_SECRET_KEY \
  --data-file=- --project=localpulse-469114 <<< "new-key"

# 2. Disable old version
gcloud secrets versions disable <OLD_VERSION> \
  --secret=SUPABASE_SECRET_KEY --project=localpulse-469114

# 3. Redeploy services
./deploy/frontend.sh
./deploy/enrichment.sh
```

**Vulnerable Container:**
```bash
# 1. Build patched image
docker build -t gcr.io/localpulse-469114/frontend:patched \
  -f deploy/Dockerfile.frontend .

# 2. Deploy patched version
gcloud run deploy frontend \
  --image=gcr.io/localpulse-469114/frontend:patched \
  --region=europe-west1

# 3. Verify fix
trivy image gcr.io/localpulse-469114/frontend:patched
```

**Compromised Container:**
```bash
# 1. Deploy fresh container (immutable = clean slate)
gcloud run services update frontend \
  --region=europe-west1 \
  --update-env-vars="FORCE_RESTART=$(date +%s)"

# 2. Review and rotate any potentially exposed credentials
# 3. Check for data exfiltration in logs
```

#### 3.2 Prevent Recurrence

- [ ] Add Semgrep rule to detect this pattern
- [ ] Add pre-commit hook to block
- [ ] Update Gitleaks config if secret type
- [ ] Add monitoring for this attack vector

---

### Phase 4: Recovery (24-72 hours)

#### 4.1 Verify Clean State

```bash
# Full security scan
pre-commit run --all-files
gitleaks detect --source . --verbose
trivy fs . --scanners vuln,secret,misconfig
checkov -d . --config-file .checkov.yaml

# Verify no secrets in current state
gitleaks detect --source . --no-git
```

#### 4.2 Restore Normal Operations

- [ ] All services healthy
- [ ] Monitoring active
- [ ] Alerting working
- [ ] Users notified (if required)

#### 4.3 Update Documentation

- [ ] Incident timeline documented
- [ ] Root cause documented
- [ ] Remediation steps documented
- [ ] Lessons learned captured

---

### Phase 5: Post-Incident (72 hours - 1 week)

#### 5.1 Post-Mortem Meeting

**Agenda:**
1. Incident timeline review
2. What worked well
3. What could be improved
4. Action items

#### 5.2 Post-Mortem Document

```markdown
# Security Incident Post-Mortem

**Date:** YYYY-MM-DD
**Severity:** P1/P2/P3/P4
**Duration:** X hours

## Summary
Brief description of what happened.

## Timeline
- HH:MM - Incident detected
- HH:MM - Response team assembled
- HH:MM - Containment achieved
- HH:MM - Root cause identified
- HH:MM - Fix deployed
- HH:MM - Incident closed

## Root Cause
What vulnerability or issue led to this incident.

## Impact
- Users affected: X
- Data exposed: None/Description
- Services impacted: List

## Resolution
What was done to fix the immediate issue.

## Prevention
What changes will prevent this from happening again.

## Action Items
- [ ] Action 1 - Owner - Due date
- [ ] Action 2 - Owner - Due date
```

---

## Incident Communication Templates

### Internal Notification (Slack/Email)

```
🚨 SECURITY INCIDENT - P[X]

**Status:** Investigating / Contained / Resolved
**Affected:** [Service/Data]
**Severity:** P[1-4]

**Summary:**
Brief description of the incident.

**Current Actions:**
- What is being done right now

**ETA for Resolution:** X hours

**Incident Lead:** @person
```

### User Notification (If Required)

```
Subject: Security Notice - [Brief Description]

We recently identified a security issue that may have affected your account.

What happened:
[Clear, non-technical description]

What we did:
[Actions taken to address the issue]

What you should do:
[Any user actions required]

We take security seriously and apologize for any inconvenience.
```

---

## Quick Reference Commands

### Investigate
```bash
# Recent logs
gcloud logs tail --service=<SERVICE> --region=europe-west1

# Specific time range
gcloud logging read "resource.labels.service_name=<SERVICE> AND timestamp>=\"2024-01-01T00:00:00Z\"" \
  --limit=100 --format=json

# Failed requests
gcloud logging read "httpRequest.status>=400 AND resource.labels.service_name=<SERVICE>" \
  --limit=50
```

### Contain
```bash
# Stop traffic to service
gcloud run services update <SERVICE> --region=europe-west1 --no-traffic

# Rotate secret
gcloud secrets versions add <SECRET> --data-file=- <<< "new-value"

# Redeploy clean
./deploy/<service>.sh
```

### Recover
```bash
# Restore traffic
gcloud run services update <SERVICE> --region=europe-west1 --traffic=LATEST=100

# Verify health
curl $(gcloud run services describe <SERVICE> --region=europe-west1 --format='value(status.url)')/health

# Full security scan
pre-commit run --all-files
```
