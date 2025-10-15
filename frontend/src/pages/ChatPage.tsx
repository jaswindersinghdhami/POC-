import { useEffect, useMemo, useState } from 'react';
import ChatLayout from '../components/layout/ChatLayout';
import useAuthStore from '../store/authStore';
import useChatStore from '../store/chatStore';
import useChatSocket from '../hooks/useChatSocket';

function ChatPage() {
  const token = useAuthStore((state) => state.token);
  const user = useAuthStore((state) => state.user);
  const logout = useAuthStore((state) => state.logout);

  const conversations = useChatStore((state) => state.conversations);
  const activeConversationId = useChatStore((state) => state.activeConversationId);
  const selectConversation = useChatStore((state) => state.selectConversation);
  const loadConversations = useChatStore((state) => state.loadConversations);
  const loadMessages = useChatStore((state) => state.loadMessages);
  const isLoadingConversations = useChatStore((state) => state.isLoadingConversations);
  const isLoadingMessages = useChatStore((state) => state.isLoadingMessages);
  const sendMessage = useChatStore((state) => state.sendMessage);
  const sendTyping = useChatStore((state) => state.sendTyping);
  const messagesByConversation = useChatStore((state) => state.messages);
  const typingIndicators = useChatStore((state) => state.typingIndicators);

  const [isSending, setIsSending] = useState(false);

  const activeMessages = useMemo(() => {
    if (!activeConversationId) {
      return [];
    }

    return messagesByConversation[activeConversationId] ?? [];
  }, [messagesByConversation, activeConversationId]);

  const isMessagePending = isSending || isLoadingMessages;
  const chatSocket = useChatSocket(token);

  useEffect(() => {
    if (!token) {
      return;
    }
    void loadConversations(token);
  }, [token, loadConversations]);

  useEffect(() => {
    if (!token || !activeConversationId) {
      return;
    }

    if (activeMessages.length > 0) {
      return;
    }

    void loadMessages(activeConversationId, token);
  }, [token, activeConversationId, loadMessages, activeMessages.length]);

  const handleSendMessage = async ({ body, file }: { body: string; file?: File | null }) => {
    if (!token || !activeConversationId) {
      return;
    }

    setIsSending(true);
    try {
      await sendMessage(
        {
          conversationId: activeConversationId,
          body,
          file: file ?? undefined
        },
        token
      );
    } finally {
      setIsSending(false);
    }
  };

  const handleTyping = () => {
    if (!token || !activeConversationId) {
      return;
    }

    chatSocket.sendTyping(activeConversationId);
    void sendTyping(activeConversationId, token);
  };

  return (
    <ChatLayout
      conversations={conversations}
      activeConversationId={activeConversationId}
      onSelectConversation={selectConversation}
      messages={activeMessages}
      typingIndicators={Object.fromEntries(
        Object.entries(typingIndicators).map(([key, indicators]) => [
          key,
          indicators.map((indicator) => indicator.userName)
        ])
      )}
      isLoadingMessages={isLoadingMessages}
      isLoadingConversations={isLoadingConversations}
      isMessagePending={isMessagePending}
      onSendMessage={handleSendMessage}
      onTyping={handleTyping}
      onLogout={logout}
      currentUserId={user?.id}
    />
  );
}

export default ChatPage;
