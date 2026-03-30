import { motion } from 'framer-motion';
import Checkbox from './Checkbox';
import { formatDate, isOverdue } from '../../utils/dates';
import useTaskStore from '../../store/taskStore';
import useUIStore from '../../store/uiStore';
import { useSortable } from '@dnd-kit/sortable';
import { CSS } from '@dnd-kit/utilities';
import { useState, useRef } from 'react';
import './TaskItem.css';

export default function TaskItem({ task }) {
  const { completeTask, deleteTask } = useTaskStore();
  const { openTaskEditor, addToast } = useUIStore();
  const [swiping, setSwiping] = useState(false);
  const [swipeX, setSwipeX] = useState(0);
  const touchStartX = useRef(0);

  const {
    attributes,
    listeners,
    setNodeRef,
    transform,
    transition,
    isDragging,
  } = useSortable({ id: task.id });

  const style = {
    transform: CSS.Transform.toString(transform),
    transition,
    opacity: isDragging ? 0.5 : 1,
  };

  const handleComplete = async () => {
    const wasCompleted = await completeTask(task.id);
    if (wasCompleted) {
      // Fire confetti via custom event
      window.dispatchEvent(new CustomEvent('drift-confetti'));

      const count = useTaskStore.getState().completionCount;
      const messages = [
        'Nice work! 🎉',
        'Crushed it! 💪',
        'One down! ✨',
        'Keep going! 🚀',
      ];
      const streakMessages = [
        '3 in a row! You\'re on fire 🔥',
        'Unstoppable! 4 tasks done 🔥',
        'Task machine! 5 completed 🏆',
      ];

      let msg;
      if (count >= 5) msg = streakMessages[2];
      else if (count >= 4) msg = streakMessages[1];
      else if (count >= 3) msg = streakMessages[0];
      else msg = messages[Math.floor(Math.random() * messages.length)];

      addToast({ message: msg, type: 'celebration' });
    }
  };

  const handleTouchStart = (e) => {
    touchStartX.current = e.touches[0].clientX;
  };

  const handleTouchMove = (e) => {
    const diff = e.touches[0].clientX - touchStartX.current;
    if (diff < -10) {
      setSwiping(true);
      setSwipeX(Math.max(diff, -120));
    }
  };

  const handleTouchEnd = () => {
    if (swipeX < -80) {
      deleteTask(task.id);
      addToast({ message: 'Task deleted', type: 'info' });
    }
    setSwiping(false);
    setSwipeX(0);
  };

  const overdue = !task.completed && isOverdue(task.dueDate);

  return (
    <motion.div
      ref={setNodeRef}
      style={style}
      className={`task-item ${task.completed ? 'completed' : ''} ${isDragging ? 'dragging' : ''}`}
      layout
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, x: 60, transition: { duration: 0.3 } }}
      transition={{ duration: 0.2 }}
      onClick={() => !task.completed && openTaskEditor(task)}
      onTouchStart={handleTouchStart}
      onTouchMove={handleTouchMove}
      onTouchEnd={handleTouchEnd}
    >
      <div className="task-item-swipe-bg">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
          <path d="M3 6h18M19 6v14a2 2 0 01-2 2H7a2 2 0 01-2-2V6m3 0V4a2 2 0 012-2h4a2 2 0 012 2v2"/>
        </svg>
      </div>
      <div
        className="task-item-content"
        style={swiping ? { transform: `translateX(${swipeX}px)` } : undefined}
      >
        <div className="task-item-drag" {...attributes} {...listeners}>
          <svg width="14" height="14" viewBox="0 0 16 16" fill="currentColor">
            <circle cx="5" cy="3" r="1.5"/>
            <circle cx="11" cy="3" r="1.5"/>
            <circle cx="5" cy="8" r="1.5"/>
            <circle cx="11" cy="8" r="1.5"/>
            <circle cx="5" cy="13" r="1.5"/>
            <circle cx="11" cy="13" r="1.5"/>
          </svg>
        </div>

        <Checkbox
          checked={task.completed}
          onChange={handleComplete}
          priority={task.priority}
        />

        <div className="task-item-info">
          <span className={`task-item-title ${task.completed ? 'done' : ''}`}>
            {task.title}
          </span>
          <div className="task-item-meta">
            {task.dueDate && (
              <span className={`task-item-date ${overdue ? 'overdue' : ''}`}>
                {formatDate(task.dueDate)}
              </span>
            )}
            {task.notes && <span className="task-item-has-notes">📝</span>}
            {task.subtasks && task.subtasks.length > 0 && (
              <span className="task-item-subtasks">
                {task.subtasks.filter(s => s.completed).length}/{task.subtasks.length}
              </span>
            )}
          </div>
        </div>

        {!task.completed && (
          <div className={`task-item-priority priority-dot-${task.priority}`} />
        )}
      </div>
    </motion.div>
  );
}
