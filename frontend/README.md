# Realtime Chat Frontend

A lightweight React + Vite + TypeScript client that provides authenticated, real-time chat with media sharing.

## Tech stack

- Vite + React + TypeScript for the application shell
- Zustand for global state management with persisted auth sessions
- Native WebSocket client for real-time conversation updates and typing indicators
- Playwright for end-to-end testing

## Getting started

1. **Install dependencies**

   ```bash
   cd frontend
   npm install
   ```

2. **Configure environment variables**

   Create a `.env.local` file (optional) to override defaults:

   ```env
   VITE_API_BASE_URL=http://localhost:3000/api
   VITE_WS_BASE_URL=ws://localhost:3000/ws
   ```

   | Variable | Description | Default |
   | --- | --- | --- |
   | `VITE_API_BASE_URL` | REST API base URL used for authentication, conversations, messages, and media uploads. | `http://localhost:3000/api` |
   | `VITE_WS_BASE_URL` | WebSocket endpoint handling live chat events. | `ws://localhost:3000/ws` |

3. **Run the dev server**

   ```bash
   npm run dev
   ```

   The application will be available on `http://localhost:5173` by default.

## Available scripts

| Script | Description |
| --- | --- |
| `npm run dev` | Start the Vite development server. |
| `npm run build` | Produce a production build (TypeScript project references + Vite). |
| `npm run preview` | Preview the production build locally. |
| `npm run test:e2e` | Execute the Playwright end-to-end suite. |
| `npm run test:e2e:headed` | Run Playwright tests in headed mode for debugging. |

> **Tip:** Playwright requires browser binaries. Install them once with `npx playwright install --with-deps`.

## Application structure

```
frontend/
├── src/
│   ├── components/         # Reusable UI, chat layout, auth forms
│   ├── hooks/              # Custom hooks (WebSocket integration, guards)
│   ├── pages/              # Route-level views (auth + chat)
│   ├── services/           # API + WebSocket clients
│   ├── store/              # Zustand stores for auth and chat data
│   ├── types/              # Shared TypeScript types
│   └── utils/              # Formatters and helpers
└── tests/e2e/              # Playwright end-to-end tests
```

### Real-time behaviour

- On sign-in the client persists auth tokens in `localStorage` and hydrates the chat store.
- Conversations and message history load via REST endpoints.
- WebSocket events (`message.created`, `conversation.updated`, `typing`) are fanned into the Zustand store for instant UI updates.
- Typing notifications are debounced client-side and fall back to a REST endpoint if WebSocket delivery fails.

### Media uploads & expiry indicators

- File uploads are sent via `FormData` to the `/media` endpoint.
- Media messages render download links and surface the remaining availability using a 24-hour countdown helper.
- Local attachments show immediate optimistic feedback while the server response finalises metadata.

## End-to-end tests

The Playwright suite validates:

- Authentication screens render and route correctly.
- Chat screens load mocked conversation/message data, display media metadata, and send new messages.

Tests rely on network interception, so no backend is required when running `npm run test:e2e`.

## Accessibility & UX

- Keyboard submissions (Enter to send) and focus states are supported within the composer.
- Loading states, optimistic message delivery, and failure fallbacks are surfaced in the UI.

## Azure DevOps pipeline

A dedicated pipeline definition (`Pipelines/frontend-build.yml`) is provided to install dependencies, build the production bundle, and run Playwright in CI.

## Troubleshooting

- If REST or WebSocket endpoints differ per environment, override them via `VITE_API_BASE_URL` / `VITE_WS_BASE_URL`.
- Ensure the backend exposes CORS and WebSocket upgrades for the configured URLs.
