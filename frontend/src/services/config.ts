const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:3000/api').replace(/\/$/, '');
const wsBaseUrl = (import.meta.env.VITE_WS_BASE_URL ?? 'ws://localhost:3000/ws').replace(/\/$/, '');

export const API_BASE_URL = apiBaseUrl;
export const WS_BASE_URL = wsBaseUrl;
