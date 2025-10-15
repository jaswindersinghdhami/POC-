import clsx from 'clsx';
import type { Conversation } from '../../types/chat';
import { formatConversationTimestamp, formatParticipants } from '../../utils/formatters';
import './ConversationList.css';

interface ConversationListProps {
  conversations: Conversation[];
  activeConversationId: string | null;
  onSelectConversation: (conversationId: string) => void;
  typingIndicators?: Record<string, string[]>;
  isLoading?: boolean;
}

function ConversationList({
  conversations,
  activeConversationId,
  onSelectConversation,
  typingIndicators = {},
  isLoading
}: ConversationListProps) {
  if (isLoading) {
    return (
      <aside className="conversation-list">
        <header className="conversation-list__header">
          <h2>Conversations</h2>
        </header>
        <div className="conversation-list__empty">Loading conversations…</div>
      </aside>
    );
  }

  if (conversations.length === 0) {
    return (
      <aside className="conversation-list">
        <header className="conversation-list__header">
          <h2>Conversations</h2>
        </header>
        <div className="conversation-list__empty">
          You have no conversations yet. Start by creating a new one from the backend.
        </div>
      </aside>
    );
  }

  return (
    <aside className="conversation-list">
      <header className="conversation-list__header">
        <h2>Conversations</h2>
      </header>
      <ul className="conversation-list__items">
        {conversations.map((conversation) => {
          const isActive = conversation.id === activeConversationId;
          const typing = typingIndicators[conversation.id];
          const lastMessagePreview = conversation.lastMessage?.media
            ? `📎 ${conversation.lastMessage.media.fileName}`
            : conversation.lastMessage?.body ?? 'No messages yet';

          return (
            <li key={conversation.id}>
              <button
                type="button"
                className={clsx('conversation-list__item', isActive && 'conversation-list__item--active')}
                onClick={() => onSelectConversation(conversation.id)}
              >
                <div className="conversation-list__item-headline">
                  <span className="conversation-list__item-title">{conversation.title}</span>
                  <span className="conversation-list__item-meta">
                    {formatConversationTimestamp(conversation.updatedAt)}
                  </span>
                </div>
                <div className="conversation-list__item-participants">
                  {formatParticipants(conversation.participants)}
                </div>
                <p className="conversation-list__item-subtitle">
                  {typing && typing.length > 0 ? (
                    <span className="conversation-list__typing">{typing.join(', ')} typing…</span>
                  ) : (
                    lastMessagePreview
                  )}
                </p>
              </button>
            </li>
          );
        })}
      </ul>
    </aside>
  );
}

export default ConversationList;
