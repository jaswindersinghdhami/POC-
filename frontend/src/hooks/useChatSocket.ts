import { useEffect } from 'react';
import chatWebSocketClient from '../services/websocketClient';
import useChatStore from '../store/chatStore';

export default function useChatSocket(token: string | null | undefined) {
  const addMessage = useChatStore((state) => state.addMessage);
  const upsertConversation = useChatStore((state) => state.upsertConversation);
  const setTyping = useChatStore((state) => state.setTyping);

  useEffect(() => {
    if (!token) {
      chatWebSocketClient.close();
      return;
    }

    const unsubscribe = chatWebSocketClient.onEvent((event) => {
      switch (event.type) {
        case 'message.created':
          addMessage(event.payload);
          break;
        case 'conversation.updated':
          upsertConversation(event.payload);
          break;
        case 'typing':
          setTyping(event.payload.conversationId, event.payload.userId, event.payload.userName);
          break;
        default:
          break;
      }
    });

    chatWebSocketClient.connect(token);

    return () => {
      unsubscribe();
      chatWebSocketClient.close();
    };
  }, [token, addMessage, upsertConversation, setTyping]);

  return chatWebSocketClient;
}
