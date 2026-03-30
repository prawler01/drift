import useTaskStore from '../../store/taskStore';
import useUIStore from '../../store/uiStore';
import TaskList from '../tasks/TaskList';
import AISummary from '../ai/AISummary';
import StreakBadge from '../feedback/StreakBadge';
import './MainPanel.css';

export default function MainPanel() {
  const { lists, activeListId } = useTaskStore();
  const { openTaskEditor, setSidebarOpen } = useUIStore();

  const activeList = activeListId !== null
    ? lists.find(l => l.id === activeListId)
    : null;

  const title = activeList ? `${activeList.icon} ${activeList.name}` : 'All Tasks';
  const subtitle = activeList ? null : 'One thing at a time.';

  return (
    <main className="main-panel">
      {/* Header */}
      <header className="main-header">
        <div className="main-header-left">
          <button
            className="btn-icon mobile-menu-btn"
            onClick={() => setSidebarOpen(true)}
            aria-label="Open menu"
          >
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
              <path d="M3 12h18M3 6h18M3 18h18"/>
            </svg>
          </button>
          <div>
            <h1 className="heading-1 main-title">{title}</h1>
            {subtitle && <p className="main-subtitle text-small">{subtitle}</p>}
          </div>
        </div>
        <div className="main-header-right">
          <div className="mobile-streak">
            <StreakBadge />
          </div>
          <button
            className="btn btn-primary add-task-btn"
            onClick={() => openTaskEditor()}
            id="add-task-button"
          >
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round">
              <path d="M12 5v14M5 12h14"/>
            </svg>
            <span className="add-task-label">New Task</span>
          </button>
        </div>
      </header>

      {/* AI Summary */}
      <div className="main-body">
        <AISummary />
        <TaskList />
      </div>

      {/* FAB for mobile */}
      <button
        className="fab"
        onClick={() => openTaskEditor()}
        aria-label="Add task"
        id="fab-add-task"
      >
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round">
          <path d="M12 5v14M5 12h14"/>
        </svg>
      </button>
    </main>
  );
}
