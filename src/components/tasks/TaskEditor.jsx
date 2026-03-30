import { useState, useEffect, useRef } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import useTaskStore from '../../store/taskStore';
import useUIStore from '../../store/uiStore';
import { parseSmartAdd, breakdownTask } from '../../ai/client';
import { toLocalDateTimeValue } from '../../utils/dates';
import './TaskEditor.css';

export default function TaskEditor() {
  const { addTask, updateTask, deleteTask, lists } = useTaskStore();
  const { taskEditorOpen, editingTask, closeTaskEditor, addToast, setSaveStatus } = useUIStore();

  const [title, setTitle] = useState('');
  const [notes, setNotes] = useState('');
  const [dueDate, setDueDate] = useState('');
  const [priority, setPriority] = useState('medium');
  const [listId, setListId] = useState(null);
  const [smartMode, setSmartMode] = useState(false);
  const [smartInput, setSmartInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [subtasks, setSubtasks] = useState([]);
  const [breakingDown, setBreakingDown] = useState(false);

  const titleRef = useRef(null);
  const saveTimeout = useRef(null);

  useEffect(() => {
    if (taskEditorOpen && editingTask) {
      setTitle(editingTask.title || '');
      setNotes(editingTask.notes || '');
      setDueDate(toLocalDateTimeValue(editingTask.dueDate));
      setPriority(editingTask.priority || 'medium');
      setListId(editingTask.listId || null);
      setSubtasks(editingTask.subtasks || []);
    } else if (taskEditorOpen) {
      setTitle('');
      setNotes('');
      setDueDate('');
      setPriority('medium');
      setListId(lists[0]?.id || null);
      setSubtasks([]);
      setSmartMode(false);
      setSmartInput('');
    }
  }, [taskEditorOpen, editingTask]);

  useEffect(() => {
    if (taskEditorOpen && titleRef.current) {
      setTimeout(() => titleRef.current?.focus(), 100);
    }
  }, [taskEditorOpen]);

  // Auto-save for editing (debounced)
  useEffect(() => {
    if (!editingTask || !taskEditorOpen) return;
    clearTimeout(saveTimeout.current);
    setSaveStatus('saving');
    saveTimeout.current = setTimeout(() => {
      updateTask(editingTask.id, {
        title: title.trim() || editingTask.title,
        notes: notes.trim() || null,
        dueDate: dueDate ? new Date(dueDate).toISOString() : null,
        priority,
        listId,
        subtasks,
      });
      setSaveStatus('saved');
    }, 500);
    return () => clearTimeout(saveTimeout.current);
  }, [title, notes, dueDate, priority, listId, subtasks]);

  const handleSmartAdd = async () => {
    if (!smartInput.trim()) return;
    setLoading(true);
    try {
      const parsed = await parseSmartAdd(smartInput);
      setTitle(parsed.title || smartInput);
      setNotes(parsed.notes || '');
      setDueDate(parsed.dueDate ? toLocalDateTimeValue(parsed.dueDate) : '');
      setPriority(parsed.priority || 'medium');
      setSmartMode(false);
      addToast({ message: 'Parsed with AI ✨', type: 'success' });
    } catch (err) {
      addToast({ message: 'Could not parse. Try again.', type: 'error' });
    }
    setLoading(false);
  };

  const handleBreakdown = async () => {
    if (!title.trim()) return;
    setBreakingDown(true);
    try {
      const result = await breakdownTask(title, notes);
      if (result && result.length > 0) {
        setSubtasks(result.map(s => ({ title: s, completed: false })));
        addToast({ message: `Broken into ${result.length} subtasks ✨`, type: 'success' });
      }
    } catch (err) {
      addToast({ message: 'Could not break down task.', type: 'error' });
    }
    setBreakingDown(false);
  };

  const handleSave = async () => {
    if (!title.trim()) return;
    const taskData = {
      title: title.trim(),
      notes: notes.trim() || null,
      dueDate: dueDate ? new Date(dueDate).toISOString() : null,
      priority,
      listId,
      subtasks,
    };

    if (editingTask) {
      await updateTask(editingTask.id, taskData);
    } else {
      await addTask(taskData);
    }

    addToast({ message: editingTask ? 'Task updated' : 'Task added ✨', type: 'success' });
    closeTaskEditor();
  };

  const handleDelete = async () => {
    if (editingTask) {
      await deleteTask(editingTask.id);
      addToast({ message: 'Task deleted', type: 'info' });
      closeTaskEditor();
    }
  };

  const toggleSubtask = (index) => {
    const updated = [...subtasks];
    updated[index] = { ...updated[index], completed: !updated[index].completed };
    setSubtasks(updated);
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) {
      handleSave();
    }
    if (e.key === 'Escape') {
      closeTaskEditor();
    }
  };

  return (
    <AnimatePresence>
      {taskEditorOpen && (
        <>
          <motion.div
            className="task-editor-overlay"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={closeTaskEditor}
          />
          <motion.div
            className="task-editor"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            transition={{ type: 'spring', damping: 25, stiffness: 300 }}
            onKeyDown={handleKeyDown}
          >
            <div className="task-editor-header">
              <h2 className="heading-3">{editingTask ? 'Edit Task' : 'New Task'}</h2>
              <div className="task-editor-actions-top">
                {editingTask && (
                  <button className="btn-ghost text-small" onClick={handleDelete}
                    style={{ color: 'var(--danger)' }}>
                    Delete
                  </button>
                )}
                <button className="btn-icon" onClick={closeTaskEditor} aria-label="Close">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
                    <path d="M18 6L6 18M6 6l12 12"/>
                  </svg>
                </button>
              </div>
            </div>

            {/* Smart Add Toggle */}
            {!editingTask && (
              <div className="smart-add-toggle">
                <button
                  className={`btn ${smartMode ? 'btn-primary' : 'btn-secondary'}`}
                  onClick={() => setSmartMode(!smartMode)}
                  style={{ fontSize: 'var(--text-xs)' }}
                >
                  ✨ Smart Add
                </button>
              </div>
            )}

            {smartMode ? (
              <div className="smart-add-section">
                <textarea
                  className="textarea-field"
                  placeholder='Try: "Call dentist tomorrow at 3pm - high priority"'
                  value={smartInput}
                  onChange={(e) => setSmartInput(e.target.value)}
                  rows={3}
                />
                <button
                  className="btn btn-primary"
                  onClick={handleSmartAdd}
                  disabled={loading || !smartInput.trim()}
                >
                  {loading ? 'Parsing...' : 'Parse with AI ✨'}
                </button>
              </div>
            ) : (
              <div className="task-editor-form">
                <input
                  ref={titleRef}
                  className="input-field task-title-input"
                  placeholder="What's on your mind?"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                />

                <textarea
                  className="textarea-field"
                  placeholder="Add notes... (optional)"
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                  rows={3}
                />

                <div className="task-editor-row">
                  <label className="text-caption">Due date</label>
                  <input
                    type="datetime-local"
                    className="input-field"
                    value={dueDate}
                    onChange={(e) => setDueDate(e.target.value)}
                  />
                </div>

                <div className="task-editor-row">
                  <label className="text-caption">Priority</label>
                  <div className="priority-selector">
                    {['low', 'medium', 'high'].map(p => (
                      <button
                        key={p}
                        className={`priority-pill priority-${p} ${priority === p ? 'active' : ''}`}
                        onClick={() => setPriority(p)}
                      >
                        {p}
                      </button>
                    ))}
                  </div>
                </div>

                <div className="task-editor-row">
                  <label className="text-caption">List</label>
                  <div className="list-selector">
                    {lists.map(l => (
                      <button
                        key={l.id}
                        className={`list-pill ${listId === l.id ? 'active' : ''}`}
                        onClick={() => setListId(l.id)}
                      >
                        {l.icon} {l.name}
                      </button>
                    ))}
                  </div>
                </div>

                {/* Subtasks */}
                {subtasks.length > 0 && (
                  <div className="subtasks-section">
                    <label className="text-caption">Subtasks</label>
                    {subtasks.map((st, i) => (
                      <div key={i} className="subtask-item" onClick={() => toggleSubtask(i)}>
                        <div className={`subtask-check ${st.completed ? 'done' : ''}`}>
                          {st.completed && '✓'}
                        </div>
                        <span className={st.completed ? 'subtask-done' : ''}>{st.title}</span>
                      </div>
                    ))}
                  </div>
                )}

                {/* Break down button */}
                {title.trim() && (
                  <button
                    className="btn btn-secondary breakdown-btn"
                    onClick={handleBreakdown}
                    disabled={breakingDown}
                  >
                    {breakingDown ? 'Breaking down...' : '🧩 Help me break this down'}
                  </button>
                )}
              </div>
            )}

            <div className="task-editor-footer">
              <span className="text-small" style={{ color: 'var(--text-tertiary)' }}>
                {editingTask ? 'Auto-saves as you type' : 'Ctrl+Enter to save'}
              </span>
              {!editingTask && (
                <button
                  className="btn btn-primary"
                  onClick={handleSave}
                  disabled={!title.trim()}
                >
                  Add Task
                </button>
              )}
            </div>
          </motion.div>
        </>
      )}
    </AnimatePresence>
  );
}
