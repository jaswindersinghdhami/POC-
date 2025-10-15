import type { Message } from '../../types/chat';
import { describeExpiry, formatMessageTimestamp } from '../../utils/formatters';
import './MessageThread.css';

interface MessageThreadProps {
  messages: Message[];
  currentUserId?: string;
  isLoading?: boolean;
}

function MessageThread({ messages, currentUserId, isLoading }: MessageThreadProps) {
  if (isLoading) {
    return <div className="message-thread message-thread--centered">Loading messages…</div>;
  }

  if (messages.length === 0) {
    return <div className="message-thread message-thread--centered">No messages yet.</div>;
  }

  return (
    <div className="message-thread">
      {messages.map((message) => {
        const isOwn = message.sender.id === currentUserId;
        const senderName = message.sender.displayName || 'Unknown user';
        return (
          <article
            key={message.id}
            className={`message-thread__item ${isOwn ? 'message-thread__item--own' : ''}`}
          >
            <header className="message-thread__meta">
              <span className="message-thread__author">{isOwn ? 'You' : senderName}</span>
              <time dateTime={message.sentAt}>{formatMessageTimestamp(message.sentAt)}</time>
            </header>
            {message.body ? <p className="message-thread__body">{message.body}</p> : null}
            {message.media ? (
              <div className="message-thread__attachment">
                <a href={message.media.url} target="_blank" rel="noreferrer" download>
                  📎 {message.media.fileName}
                </a>
                <span className="message-thread__attachment-expiry">
                  {describeExpiry(message.media.expiresAt)}
                </span>
              </div>
            ) : null}
            {message.status && message.status !== 'sent' ? (
              <span
                className={`message-thread__status message-thread__status--${message.status}`}
              >
                {message.status === 'sending' ? 'Sending…' : 'Delivery failed'}
              </span>
            ) : null}
          </article>
        );
      })}
    </div>
  );
}

export default MessageThread;
