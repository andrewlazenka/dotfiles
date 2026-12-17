---
name: tailscale-app
description: Publish a Docker Compose app privately at an app-named HTTPS URL using Tailscale Services. Use when setting up an app.tailnet.ts.net URL without ports or troubleshooting this setup.
---

# Publish an app on the tailnet

Goal: `https://APP.TAILNET.ts.net/`, independent of the machine name. Use Tailscale Services, not Funnel (public exposure) or ordinary machine-named Serve.

## Workflow

1. Inspect the server over SSH: Compose files and overrides, actual application listening port, Tailscale version, tags, existing Serve configuration, Services, and access policy. Reuse working configuration. Discover API tooling/credentials if available; consult current Tailscale docs for API syntax. Never print credentials.
2. Bind the container port to localhost in Compose: `"127.0.0.1:HOST_PORT:CONTAINER_PORT"`. Confirm the container port from logs/config, not merely Docker's EXPOSE metadata. Ask before removing existing direct access.
3. From the correct Compose project directory, run `docker compose up -d SERVICE`. Verify `docker compose config`, `docker ps`, and `curl -v --max-time 10 http://127.0.0.1:HOST_PORT/`. A login redirect is healthy. Force recreation only if needed; preserve volumes.
4. The host must have a tag-based identity. Ask before tagging: this replaces its user identity and can affect ACLs/SSH. Preserve administrative access.
5. Create/update Service `svc:APP` through the admin API or console. Its required endpoint is **`tcp:443`**, not the backend port.
6. On the server, run:
   ```bash
   tailscale serve --service=svc:APP --https=443 http://127.0.0.1:HOST_PORT
   tailscale serve status
   ```
   Service mode runs in the background. Tailscale provisions and renews the HTTPS certificate automatically; the hostname appears in public certificate-transparency logs.
7. Approve the host advertisement via API/console; reuse existing auto-approval if configured. Confirm Service status **Connected**, with no missing-required-ports warning.
8. Verify existing access rules permit the intended clients to reach `svc:APP` on TCP 443. Approval is not access permission. Ask before policy changes; merge narrowly scoped grants, never replace the policy or add broad access casually:
   ```json
   { "src": ["USER_EMAIL"], "dst": ["svc:APP"], "ip": ["tcp:443"] }
   ```
9. Test from the user's client: `curl -v --max-time 15 https://APP.TAILNET.ts.net/`. Use the actual URL from Serve output. Report any client-side verification that could not be performed.

## Troubleshooting

- Localhost curl fails: fix Docker binding, actual app port, or app startup before touching Tailscale.
- DNS resolves but TCP times out: check Service status/endpoints, access policy, client connectivity and routes. Linux clients older than 1.94 require `tailscale set --accept-routes=true`; explain that this also accepts other subnet routes, or suggest upgrading.
- HTTPS connects but returns proxy errors: inspect backend reachability and Serve target.
- After changing approval/endpoints, allow brief propagation and retry before making speculative changes.

Return the final URL and a short summary of changes. If admin access is unavailable, complete the server work and provide only the remaining console steps.
