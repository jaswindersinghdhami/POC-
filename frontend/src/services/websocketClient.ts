import { WS_BASE_URL } from './config';
import type { ChatEvent } from '../types/chat';

type EventHandler = (event: ChatEvent) => void;

class ChatWebSocketClient {
  private socket: WebSocket | null = null;
  private token: string | null = null;
  private handlers = new Set<EventHandler>();
  private reconnectTimer: number | null = null;
  private readonly reconnectDelay = 5000;

  connect(token: string) {
    this.token = token;

    if (typeof window === 'undefined') {
      return;
    }

    if (this.socket && (this.socket.readyState === WebSocket.OPEN || this.socket.readyState === WebSocket.CONNECTING)) {
      return;
    }

    this.createSocket();
  }

  onEvent(handler: EventHandler) {
    this.handlers.add(handler);
    return () => {
      this.handlers.delete(handler);
    };
  }

  sendTyping(conversationId: string) {
    this.send({ type: 'typing', payload: { conversationId } });
  }

  close() {
    if (this.socket) {
      this.socket.close();
      this.socket = null;
    }
    if (this.reconnectTimer) {
      window.clearTimeout(this.reconnectTimer);
      this.reconnectTimer = null;
    }
  }

  private createSocket() {
    if (!this.token) {
      return;
    }

    if (typeof window === 'undefined') {
      return;
    }

    const url = new URL(WS_BASE_URL);
    url.searchParams.set('token', this.token);

    this.socket = new WebSocket(url.toString());

    this.socket.addEventListener('open', () => {
      if (this.reconnectTimer) {
        window.clearTimeout(this.reconnectTimer);
        this.reconnectTimer = null;
      }
    });

    this.socket.addEventListener('message', (event) => {
      try {
        const payload = JSON.parse(event.data) as ChatEvent;
        this.handlers.forEach((handler) => handler(payload));
      } catch (error) {
        console.warn('Failed to parse websocket payload', error);
      }
    });

    this.socket.addEventListener('close', () => {
      this.scheduleReconnect();
    });

    this.socket.addEventListener('error', () => {
      this.socket?.close();
    });
  }

  private scheduleReconnect() {
    if (!this.token || typeof window === 'undefined') {
      return;
    }

    if (this.reconnectTimer) {
      return;
    }

    this.reconnectTimer = window.setTimeout(() => {
      this.reconnectTimer = null;
      this.createSocket();
    }, this.reconnectDelay);
  }

  private send(data: unknown) {
    if (this.socket?.readyState === WebSocket.OPEN) {
      this.socket.send(JSON.stringify(data));
    }
  }
}

const chatWebSocketClient = new ChatWebSocketClient();

export default chatWebSocketClient;
