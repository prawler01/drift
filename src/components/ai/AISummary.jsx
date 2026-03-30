import { useState, useEffect } from 'react';
import { motion } from 'framer-motion';
import useTaskStore from '../../store/taskStore';
import { getDailySummary } from '../../ai/client';
import './AISummary.css';

export default function AISummary() {
  const tasks = useTaskStore(s => s.tasks);
  const [summary, setSummary] = useState(null);
  const [loading, setLoading] = useState(false);
  const [dismissed, setDismissed] = useState(false);

  useEffect(() => {
    // Auto-generate summary when there are tasks
    if (tasks.length > 0 && !summary && !dismissed) {
      generateSummary();
    }
  }, [tasks.length]);

  const generateSummary = async () => {
    setLoading(true);
    const result = await getDailySummary(tasks);
    setSummary(result);
    setLoading(false);
  };

  if (dismissed || (!summary && !loading)) return null;

  return (
    <motion.div
      className="ai-summary"
      initial={{ opacity: 0, y: -10 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: -10 }}
    >
      <div className="ai-summary-header">
        <span className="ai-summary-badge">✨ AI Summary</span>
        <button
          className="btn-icon"
          onClick={() => setDismissed(true)}
          aria-label="Dismiss"
        >
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
            <path d="M18 6L6 18M6 6l12 12"/>
          </svg>
        </button>
      </div>
      {loading ? (
        <div className="ai-summary-loading">
          <div className="ai-summary-shimmer"></div>
        </div>
      ) : summary ? (
        <div className="ai-summary-content">
          <p className="ai-summary-message">{summary.message}</p>
          {summary.suggestion && (
            <p className="ai-summary-suggestion">
              <strong>Focus on:</strong> {summary.suggestion}
            </p>
          )}
        </div>
      ) : null}
      <button className="btn-ghost text-small" onClick={generateSummary} style={{ alignSelf: 'flex-start' }}>
        ↻ Refresh
      </button>
    </motion.div>
  );
}
