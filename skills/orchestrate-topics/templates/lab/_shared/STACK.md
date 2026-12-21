# Shared stack

Delete this file if the topics share no running services.

The shared stack runs in the herdr tab `{{stack tab}}`. Agents call it. They never restart or stop it.

| Service | Start command | Port | Health check |
|---|---|---|---|
| {{service}} | `{{command}}` | {{port}} | `{{curl command}}` |

## Port blocks

Each agent runs its own instances on its own ports, with its own database name.

| Agent | Ports | Database |
|---|---|---|
| {{agent}} | {{8101-8109}} | `{{db}}_{{agent}}` |

## Test data

- Agents can use: {{the paths of the test or synthetic data}}.
- Never send to a hosted model: {{the data that must stay local}}.
