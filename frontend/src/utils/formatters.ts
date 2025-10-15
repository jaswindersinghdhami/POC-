import dayjs from 'dayjs';
import relativeTime from 'dayjs/plugin/relativeTime';

dayjs.extend(relativeTime);

export function formatConversationTimestamp(timestamp: string) {
  return dayjs(timestamp).fromNow();
}

export function formatMessageTimestamp(timestamp: string) {
  return dayjs(timestamp).format('HH:mm');
}

export function describeExpiry(expiresAt: string) {
  const expiry = dayjs(expiresAt);
  if (!expiry.isValid()) {
    return 'Expiry unknown';
  }

  const now = dayjs();
  const diffMinutes = expiry.diff(now, 'minute');

  if (diffMinutes <= 0) {
    return 'Expired';
  }

  if (diffMinutes < 60) {
    return `Expires in ${diffMinutes} minute${diffMinutes === 1 ? '' : 's'}`;
  }

  const diffHours = Math.ceil(diffMinutes / 60);
  return `Expires in ${diffHours} hour${diffHours === 1 ? '' : 's'}`;
}

export function formatParticipants(participants: { displayName: string }[], limit = 3) {
  const names = participants.map((participant) => participant.displayName).filter(Boolean);
  if (names.length <= limit) {
    return names.join(', ');
  }

  const visible = names.slice(0, limit).join(', ');
  return `${visible} +${names.length - limit}`;
}
