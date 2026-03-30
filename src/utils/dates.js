export function formatDate(dateStr) {
  if (!dateStr) return '';
  const date = new Date(dateStr);
  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const tomorrow = new Date(today);
  tomorrow.setDate(tomorrow.getDate() + 1);
  const target = new Date(date.getFullYear(), date.getMonth(), date.getDate());

  if (target.getTime() === today.getTime()) {
    return 'Today' + formatTime(date);
  }
  if (target.getTime() === tomorrow.getTime()) {
    return 'Tomorrow' + formatTime(date);
  }

  const diff = Math.floor((target - today) / (1000 * 60 * 60 * 24));
  if (diff < 0) {
    return `${Math.abs(diff)}d overdue`;
  }
  if (diff < 7) {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return days[date.getDay()] + formatTime(date);
  }

  return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric' }) + formatTime(date);
}

function formatTime(date) {
  const h = date.getHours();
  const m = date.getMinutes();
  if (h === 0 && m === 0) return '';
  return ' · ' + date.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });
}

export function isOverdue(dateStr) {
  if (!dateStr) return false;
  return new Date(dateStr) < new Date();
}

export function isDueToday(dateStr) {
  if (!dateStr) return false;
  const date = new Date(dateStr);
  const now = new Date();
  return date.toDateString() === now.toDateString();
}

export function toLocalDateTimeValue(dateStr) {
  if (!dateStr) return '';
  const d = new Date(dateStr);
  const pad = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
}
