import useTaskStore from '../../store/taskStore';
import './StreakBadge.css';

export default function StreakBadge() {
  const streak = useTaskStore(s => s.streak);

  if (streak === 0) return null;

  return (
    <div className="streak-badge" title={`${streak}-day streak!`}>
      <span className="streak-fire">🔥</span>
      <span className="streak-count">{streak}-day streak</span>
    </div>
  );
}
