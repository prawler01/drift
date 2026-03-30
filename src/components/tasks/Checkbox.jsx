import { motion } from 'framer-motion';
import './Checkbox.css';

export default function Checkbox({ checked, onChange, priority = 'medium' }) {
  const colorMap = {
    high: 'var(--priority-high)',
    medium: 'var(--accent)',
    low: 'var(--priority-low)',
  };

  const color = colorMap[priority] || colorMap.medium;

  return (
    <button
      className={`checkbox ${checked ? 'checked' : ''}`}
      onClick={(e) => { e.stopPropagation(); onChange(); }}
      aria-label={checked ? 'Mark incomplete' : 'Mark complete'}
      style={{ '--check-color': color }}
    >
      <svg width="20" height="20" viewBox="0 0 20 20" fill="none">
        <rect
          x="1" y="1" width="18" height="18" rx="6"
          stroke={checked ? color : 'var(--border-hover)'}
          strokeWidth="1.5"
          fill={checked ? color : 'transparent'}
          className="checkbox-box"
        />
        {checked && (
          <motion.path
            d="M6 10L9 13L14 7"
            stroke="var(--bg-primary)"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            initial={{ pathLength: 0 }}
            animate={{ pathLength: 1 }}
            transition={{ duration: 0.3, ease: 'easeOut' }}
          />
        )}
      </svg>
    </button>
  );
}
