import { motion } from 'framer-motion';
import './EmptyState.css';

const states = {
  'no-tasks': {
    emoji: '🌿',
    heading: 'Nothing here yet.',
    subtext: "What needs doing?",
    hint: 'Press N to add a task',
  },
  'all-done': {
    emoji: '🌿',
    heading: 'All caught up',
    subtext: "You're free. Enjoy it.",
    hint: null,
  },
  'no-list': {
    emoji: '📋',
    heading: 'No lists yet',
    subtext: 'Create your first list to organize tasks.',
    hint: null,
  },
};

export default function EmptyState({ type = 'no-tasks' }) {
  const state = states[type] || states['no-tasks'];

  return (
    <motion.div
      className="empty-state"
      initial={{ opacity: 0, y: 16 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5, delay: 0.1 }}
    >
      <span className="empty-state-emoji">{state.emoji}</span>
      <h2 className="heading-2 empty-state-heading">{state.heading}</h2>
      <p className="empty-state-subtext">{state.subtext}</p>
      {state.hint && (
        <span className="empty-state-hint">{state.hint}</span>
      )}
    </motion.div>
  );
}
