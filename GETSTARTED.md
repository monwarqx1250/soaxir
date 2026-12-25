# Getting Started

See the [README](README.md) for the full setup guide.

## TL;DR

```bash
# Everything in Docker
./scripts/start.sh

# Or local development with live reload
./scripts/setup.sh
./scripts/dev.sh
```

| Service    | URL                        |
| ---------- | -------------------------- |
| Frontend   | http://localhost:3000      |
| API        | http://localhost:3001      |
| API docs   | http://localhost:3001/docs |

Demo data is optional:

```bash
cd backend && npm run seed
# user1@test.com / password123
```
