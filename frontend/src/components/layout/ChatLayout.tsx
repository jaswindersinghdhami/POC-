import ConversationList from '../chat/ConversationList';
import MessageThread from '../chat/MessageThread';
import MessageInput from '../chat/MessageInput';
import Button from '../shared/Button';
import type { Conversation, Message } from '../../types/chat';
import './ChatLayout.css';

interface ChatLayoutProps {
  conversations: Conversation[];
  activeConversationId: string | null;
  messages: Message[];
  typingIndicators: Record<string, string[]>;
  isLoadingMessages: boolean;
  isLoadingConversations: boolean;
  isMessagePending: boolean;
  onSelectConversation: (conversationId: string) => void;
  onSendMessage: (payload: { body: string; file?: File | null }) => Promise<void> | void;
  onTyping: () => void;
  onLogout: () => void;
  currentUserId?: string;
}

function ChatLayout({
  conversations,
  activeConversationId,
  messages,
  typingIndicators,
  isLoadingMessages,
  isLoadingConversations,
  isMessagePending,
  onSelectConversation,
  onSendMessage,
  onTyping,
  onLogout,
  currentUserId
}: ChatLayoutProps) {
  const activeConversation = conversations.find((item) => item.id === activeConversationId) ?? null;
  const activeTyping = (activeConversationId && typingIndicators[activeConversationId]) || [];

  return (
    <main className="chat-layout">
      <ConversationList
        conversations={conversations}
        activeConversationId={activeConversationId}
        onSelectConversation={onSelectConversation}
        typingIndicators={typingIndicators}
        isLoading={isLoadingConversations}
      />
      <section className="chat-layout__stage">
        <header className="chat-layout__header">
          <div>
            <h1>{activeConversation?.title ?? 'Select a conversation'}</h1>
            {activeConversation ? (
              <span className="chat-layout__participants">
                {activeConversation.participants.map((participant) => participant.displayName).join(', ')}
              </span>
            ) : (
              <span className="chat-layout__participants">Choose a conversation to get started</span>
            )}
          </div>
          <Button variant="ghost" onClick={onLogout}>
            Log out
          </Button>
        </header>
        <MessageThread
          messages={messages}
          currentUserId={currentUserId}
          isLoading={isLoadingMessages}
        />
        {activeTyping.length > 0 ? (
          <div className="chat-layout__typing">{activeTyping.join(', ')} typing…</div>
        ) : null}
        <MessageInput
          onSend={onSendMessage}
          onTyping={onTyping}
          disabled={!activeConversation || isMessagePending}
        />
      </section>
    </main>
  );
}

export default ChatLayout;
