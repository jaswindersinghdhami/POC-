import { create } from 'zustand';
import type { Conversation, Message } from '../types/chat';
import {
  fetchConversations,
  fetchMessages,
  notifyTyping,
  sendMessage as sendMessageRequest,
  uploadMedia
} from '../services/chatService';
import useAuthStore from './authStore';

interface TypingIndicator {
  userId: string;
  userName: string;
  lastUpdated: number;
}

interface SendMessageArgs {
  conversationId: string;
  body: string;
  file?: File;
}

interface ChatStore {
  conversations: Conversation[];
  activeConversationId: string | null;
  messages: Record<string, Message[]>;
  typingIndicators: Record<string, TypingIndicator[]>;
  isLoadingConversations: boolean;
  isLoadingMessages: boolean;
  error: string | null;
  loadConversations: (token: string) => Promise<void>;
  loadMessages: (conversationId: string, token: string) => Promise<void>;
  selectConversation: (conversationId: string) => void;
  upsertConversation: (conversation: Conversation) => void;
  addMessage: (message: Message) => void;
  setTyping: (conversationId: string, userId: string, userName: string) => void;
  clearTyping: (conversationId: string, userId: string) => void;
  sendMessage: (args: SendMessageArgs, token: string) => Promise<Message | null>;
  sendTyping: (conversationId: string, token: string) => Promise<void>;
}

function mergeMessage(existing: Message[], incoming: Message): Message[] {
  const deduped = existing.filter((message) => message.id !== incoming.id);
  return [...deduped, incoming].sort((a, b) => a.sentAt.localeCompare(b.sentAt));
}

const useChatStore = create<ChatStore>((set, get) => ({
  conversations: [],
  activeConversationId: null,
  messages: {},
  typingIndicators: {},
  isLoadingConversations: false,
  isLoadingMessages: false,
  error: null,
  async loadConversations(token) {
    set({ isLoadingConversations: true, error: null });
    try {
      const conversations = await fetchConversations(token);
      conversations.sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));
      set({ conversations, isLoadingConversations: false });

      if (conversations.length > 0 && !get().activeConversationId) {
        set({ activeConversationId: conversations[0].id });
      }
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to load conversations';
      set({ error: message, isLoadingConversations: false });
    }
  },
  async loadMessages(conversationId, token) {
    set({ isLoadingMessages: true, error: null });
    try {
      const result = await fetchMessages(conversationId, token);
      set((state) => ({
        messages: {
          ...state.messages,
          [conversationId]: result.sort((a, b) => a.sentAt.localeCompare(b.sentAt))
        },
        isLoadingMessages: false
      }));
    } catch (error) {
      const message = error instanceof Error ? error.message : 'Unable to load messages';
      set({ error: message, isLoadingMessages: false });
    }
  },
  selectConversation(conversationId) {
    set({ activeConversationId: conversationId });
  },
  upsertConversation(conversation) {
    set((state) => {
      const existingIndex = state.conversations.findIndex((item) => item.id === conversation.id);
      const updated = [...state.conversations];

      if (existingIndex >= 0) {
        updated[existingIndex] = conversation;
      } else {
        updated.push(conversation);
      }

      updated.sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));

      return { conversations: updated };
    });
  },
  addMessage(message) {
    set((state) => ({
      messages: {
        ...state.messages,
        [message.conversationId]: mergeMessage(state.messages[message.conversationId] ?? [], message)
      }
    }));
  },
  setTyping(conversationId, userId, userName) {
    set((state) => {
      const entry: TypingIndicator = {
        userId,
        userName,
        lastUpdated: Date.now()
      };

      const existing = state.typingIndicators[conversationId] ?? [];
      const filtered = existing.filter((indicator) => indicator.userId !== userId);
      return {
        typingIndicators: {
          ...state.typingIndicators,
          [conversationId]: [...filtered, entry]
        }
      };
    });

    if (typeof window !== 'undefined') {
      window.setTimeout(() => {
        get().clearTyping(conversationId, userId);
      }, 3500);
    }
  },
  clearTyping(conversationId, userId) {
    set((state) => {
      const indicators = state.typingIndicators[conversationId];
      if (!indicators) {
        return state;
      }

      const filtered = indicators.filter((indicator) => indicator.userId !== userId);
      return {
        typingIndicators: {
          ...state.typingIndicators,
          [conversationId]: filtered
        }
      };
    });
  },
  async sendMessage({ conversationId, body, file }, token) {
    const authState = useAuthStore.getState();
    const sender = authState.user
      ? {
          id: authState.user.id,
          displayName: authState.user.name,
          avatarUrl: authState.user.avatarUrl
        }
      : {
          id: 'me',
          displayName: 'You'
        };

    const optimisticId = `temp-${Date.now()}`;
    let previewUrl: string | undefined;

    if (file && typeof URL !== 'undefined') {
      previewUrl = URL.createObjectURL(file);
    }

    const optimisticMessage: Message = {
      id: optimisticId,
      conversationId,
      body,
      sentAt: new Date().toISOString(),
      sender,
      status: 'sending',
      media: file
        ? {
            id: optimisticId,
            url: previewUrl ?? '',
            fileName: file.name,
            mimeType: file.type,
            size: file.size,
            expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString()
          }
        : undefined
    };

    set((state) => ({
      messages: {
        ...state.messages,
        [conversationId]: [...(state.messages[conversationId] ?? []), optimisticMessage]
      }
    }));

    try {
      let uploadedMediaId: string | undefined;
      if (file) {
        const uploaded = await uploadMedia(file, token);
        uploadedMediaId = uploaded.id;
      }

      const savedMessage = await sendMessageRequest(
        conversationId,
        {
          body,
          mediaId: uploadedMediaId
        },
        token
      );

      set((state) => {
        const updatedMessages = {
          ...state.messages,
          [conversationId]: (state.messages[conversationId] ?? []).map((message) =>
            message.id === optimisticId
              ? { ...savedMessage, status: 'sent' as const }
              : message
          )
        };

        const conversations = state.conversations
          .map((conversation) =>
            conversation.id === conversationId
              ? { ...conversation, lastMessage: savedMessage, updatedAt: savedMessage.sentAt }
              : conversation
          )
          .sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));

        return {
          messages: updatedMessages,
          conversations
        };
      });

      return savedMessage;
    } catch (error) {
      set((state) => ({
        messages: {
          ...state.messages,
          [conversationId]: (state.messages[conversationId] ?? []).map((message) =>
            message.id === optimisticId ? { ...message, status: 'failed' as const } : message
          )
        }
      }));

      throw error;
    } finally {
      if (previewUrl && typeof URL !== 'undefined') {
        URL.revokeObjectURL(previewUrl);
      }
    }
  },
  async sendTyping(conversationId, token) {
    try {
      await notifyTyping(conversationId, token);
    } catch (error) {
      console.warn('Failed to send typing indicator', error);
    }
  }
}));

export default useChatStore;
