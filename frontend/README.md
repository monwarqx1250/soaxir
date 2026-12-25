# AppifyLab Frontend

The Next.js App Router client for AppifyLab. It talks to the Fastify API in `../backend`.

## Local development

```bash
cp .env.example .env.local
npm install
npm run dev
```

The app runs at http://localhost:3000 and expects the API at
`NEXT_PUBLIC_API_URL` (default `http://localhost:3001/api`).

## Scripts

| Command         | Description                  |
| --------------- | ---------------------------- |
| `npm run dev`   | Start the development server |
| `npm run build` | Create a production build    |
| `npm start`     | Serve the production build   |
| `npm run lint`  | Run ESLint                   |

For the full project setup, database, and Docker instructions, see the
[root README](../README.md).
