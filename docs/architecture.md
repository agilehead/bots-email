# bots-email Architecture

## Overview

`bots-email` is a multi-tenant message gateway and agent runner.

- Inputs: SMTP (via Postfix LMTP handoff) and authenticated REST
- Routing: the agent is identified by its inbound email address (`agent_email`)
- Execution: run an agent OCI image per message (ephemeral) or reuse a persistent runtime (configurable)
- Isolation: support Docker and Firecracker-backed OCI execution
- Outputs: webhooks and/or email
- Retention: store raw messages and extracted artifacts for ≤ 7 days by default

## Specs

- `docs/specs/mail-gateway-agent-runner.md` is the primary behavioral spec.

