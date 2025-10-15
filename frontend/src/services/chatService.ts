import { apiRequest, uploadFormData } from './apiClient';
import type { Conversation, Message, MediaAttachment } from '../types/chat';

export interface SendMessagePayload {
  body?: string;
  mediaId?: string;
}

export interface UploadMediaResponse extends MediaAttachment {
  id: string;
}

export async function fetchConversations(token: string): Promise<Conversation[]> {
  return apiRequest<Conversation[]>('/chat/conversations', {
    method: 'GET',
    token
  });
}

export async function fetchMessages(conversationId: string, token: string): Promise<Message[]> {
  return apiRequest<Message[]>(`/chat/conversations/${conversationId}/messages`, {
    method: 'GET',
    token
  });
}

export async function sendMessage(
  conversationId: string,
  payload: SendMessagePayload,
  token: string
): Promise<Message> {
  return apiRequest<Message>(`/chat/conversations/${conversationId}/messages`, {
    method: 'POST',
    token,
    body: payload
  });
}

export async function notifyTyping(conversationId: string, token: string): Promise<void> {
  await apiRequest(`/chat/conversations/${conversationId}/typing`, {
    method: 'POST',
    token
  });
}

export async function uploadMedia(file: File, token: string): Promise<UploadMediaResponse> {
  const formData = new FormData();
  formData.append('file', file);

  return uploadFormData<UploadMediaResponse>('/media', formData, token);
}
