import { ChangeEvent, FormEvent, KeyboardEvent, useRef, useState } from 'react';
import Button from '../shared/Button';
import './MessageInput.css';

interface MessageInputProps {
  onSend: (payload: { body: string; file?: File | null }) => Promise<void> | void;
  onTyping?: () => void;
  disabled?: boolean;
}

function MessageInput({ onSend, onTyping, disabled }: MessageInputProps) {
  const [message, setMessage] = useState('');
  const [attachment, setAttachment] = useState<File | null>(null);
  const [error, setError] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  const resetForm = () => {
    setMessage('');
    setAttachment(null);
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
  };

  const submitMessage = async () => {
    if (!message.trim() && !attachment) {
      setError('Write a message or attach a file');
      return;
    }

    setError(null);
    await onSend({ body: message.trim(), file: attachment });
    resetForm();
  };

  const handleSubmit = async (event: FormEvent) => {
    event.preventDefault();
    await submitMessage();
  };

  const handleKeyDown = (event: KeyboardEvent<HTMLTextAreaElement>) => {
    if (event.key === 'Enter' && !event.shiftKey) {
      event.preventDefault();
      void submitMessage();
      return;
    }

    onTyping?.();
  };

  const handleChange = (event: ChangeEvent<HTMLTextAreaElement>) => {
    setMessage(event.target.value);
    onTyping?.();
  };

  const handleAttachmentChange = (event: ChangeEvent<HTMLInputElement>) => {
    const [file] = event.target.files ?? [];
    if (file) {
      setAttachment(file);
      setError(null);
    }
  };

  const handleClearAttachment = () => {
    setAttachment(null);
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
  };

  return (
    <form className="message-input" onSubmit={handleSubmit}>
      <textarea
        className="message-input__textarea"
        placeholder="Write a message"
        value={message}
        onChange={handleChange}
        onKeyDown={handleKeyDown}
        disabled={disabled}
        rows={2}
      />
      <div className="message-input__footer">
        <div className="message-input__left">
          <label className="message-input__upload">
            <input
              ref={fileInputRef}
              type="file"
              onChange={handleAttachmentChange}
              accept="image/*,video/*,application/pdf,application/zip"
              disabled={disabled}
            />
            <span>Attach</span>
          </label>
          {attachment ? (
            <div className="message-input__attachment">
              <span title={attachment.name}>{attachment.name}</span>
              <button type="button" onClick={handleClearAttachment}>
                Remove
              </button>
              <small>Media links expire 24 hours after upload.</small>
            </div>
          ) : null}
          {error ? <span className="message-input__error">{error}</span> : null}
        </div>
        <Button type="submit" disabled={disabled}>
          Send
        </Button>
      </div>
    </form>
  );
}

export default MessageInput;
