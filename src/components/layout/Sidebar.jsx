import { useState } from 'react';
import { motion } from 'framer-motion';
import useTaskStore from '../../store/taskStore';
import useUIStore from '../../store/uiStore';
import StreakBadge from '../feedback/StreakBadge';
import AuthButton from '../auth/AuthButton';
import './Sidebar.css';

export default function Sidebar({ user }) {
  const { lists, activeListId, setActiveList, addList, deleteList } = useTaskStore();
  const { theme, toggleTheme, sidebarOpen, setSidebarOpen, saveStatus, isOnline } = useUIStore();
  const tasks = useTaskStore(s => s.tasks);
  const [newListName, setNewListName] = useState('');
  const [showNewList, setShowNewList] = useState(false);

  const handleAddList = (e) => {
    e.preventDefault();
    if (!newListName.trim()) return;
    addList({ name: newListName.trim(), color: '#E5A64E', icon: '📋' });
    setNewListName('');
    setShowNewList(false);
  };

  const getTaskCount = (listId) => {
    return tasks.filter(t => t.listId === listId && !t.completed).length;
  };

  const totalActive = tasks.filter(t => !t.completed).length;

  return (
    <>
      <div
        className={`sidebar-overlay ${sidebarOpen ? 'visible' : ''}`}
        onClick={() => setSidebarOpen(false)}
      />
      <aside className={`sidebar ${sidebarOpen ? 'open' : ''}`}>
        {/* Logo */}
        <div className="sidebar-logo">
          <h1 className="sidebar-brand">
            <span className="sidebar-brand-icon">✓</span>
            Drift
          </h1>
          <StreakBadge />
        </div>

        {/* Save / Online status */}
        <div className="sidebar-status">
          <div className={`save-indicator ${saveStatus}`}>
            {saveStatus === 'saving' && (
              <><span className="status-dot saving"></span> Saving...</>
            )}
            {saveStatus === 'saved' && (
              <><span className="status-dot saved"></span> Saved</>
            )}
            {!isOnline && (
              <><span className="status-dot offline"></span> Offline</>
            )}
          </div>
        </div>

        {/* Navigation */}
        <nav className="sidebar-nav">
          <button
            className={`sidebar-nav-item ${activeListId === null ? 'active' : ''}`}
            onClick={() => { setActiveList(null); setSidebarOpen(false); }}
          >
            <span className="sidebar-nav-icon">📥</span>
            <span className="sidebar-nav-label">All Tasks</span>
            {totalActive > 0 && (
              <span className="sidebar-nav-count">{totalActive}</span>
            )}
          </button>

          <div className="sidebar-section-label">
            <span className="text-caption">Lists</span>
            <button
              className="btn-icon"
              onClick={() => setShowNewList(true)}
              aria-label="Add list"
              style={{ width: 24, height: 24 }}
            >
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
                <path d="M12 5v14M5 12h14"/>
              </svg>
            </button>
          </div>

          {lists.map(list => (
            <button
              key={list.id}
              className={`sidebar-nav-item ${activeListId === list.id ? 'active' : ''}`}
              onClick={() => { setActiveList(list.id); setSidebarOpen(false); }}
            >
              <span className="sidebar-nav-icon">{list.icon}</span>
              <span className="sidebar-nav-label">{list.name}</span>
              {getTaskCount(list.id) > 0 && (
                <span className="sidebar-nav-count">{getTaskCount(list.id)}</span>
              )}
            </button>
          ))}

          {showNewList && (
            <form className="sidebar-new-list" onSubmit={handleAddList}>
              <input
                autoFocus
                className="input-field"
                placeholder="List name..."
                value={newListName}
                onChange={(e) => setNewListName(e.target.value)}
                onBlur={() => !newListName.trim() && setShowNewList(false)}
                style={{ padding: '8px 12px', fontSize: 'var(--text-sm)' }}
              />
            </form>
          )}
        </nav>

        {/* Footer */}
        <div className="sidebar-footer">
          {/* Theme toggle */}
          <button className="sidebar-theme-toggle btn-ghost" onClick={toggleTheme} id="theme-toggle">
            {theme === 'dark' ? (
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
                <circle cx="12" cy="12" r="5"/>
                <path d="M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42"/>
              </svg>
            ) : (
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
                <path d="M21 12.79A9 9 0 1111.21 3 7 7 0 0021 12.79z"/>
              </svg>
            )}
            <span className="text-small">{theme === 'dark' ? 'Light mode' : 'Dark mode'}</span>
          </button>

          <AuthButton user={user} />
        </div>
      </aside>
    </>
  );
}
