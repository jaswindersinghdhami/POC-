export interface Participant {
  id: string;
  displayName: string;
  avatarUrl?: string;
}

export interface MediaAttachment {
  id?: string;
  url: string;
  fileName: string;
  mimeType: string;
  size?: number;
  expiresAt: string;
}

export interface Message {
  id: string;
  conversationId: string;
  body: string;
  sentAt: string;
  sender: Participant;
  media?: MediaAttachment;
  status?: 'sending' | 'sent' | 'failed';
}

export interface Conversation {
  id: string;
  title: string;
  participants: Participant[];
  lastMessage?: Message;
  unreadCount?: number;
  updatedAt: string;
}

export interface TypingEvent {
  conversationId: string;
  userId: string;
  userName: string;
}

export type ChatEvent =
  | { type: 'message.created'; payload: Message }
  | { type: 'conversation.updated'; payload: Conversation }
  | { type: 'typing'; payload: TypingEvent };
