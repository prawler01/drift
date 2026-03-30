import {
  DndContext,
  closestCenter,
  KeyboardSensor,
  PointerSensor,
  useSensor,
  useSensors,
} from '@dnd-kit/core';
import {
  SortableContext,
  verticalListSortingStrategy,
} from '@dnd-kit/sortable';
import { AnimatePresence } from 'framer-motion';
import TaskItem from './TaskItem';
import useTaskStore from '../../store/taskStore';
import EmptyState from '../feedback/EmptyState';
import './TaskList.css';

export default function TaskList() {
  const { getFilteredTasks, reorderTasks } = useTaskStore();
  const { active, completed } = getFilteredTasks();

  const sensors = useSensors(
    useSensor(PointerSensor, { activationConstraint: { distance: 8 } }),
    useSensor(KeyboardSensor)
  );

  const handleDragEnd = (event) => {
    const { active: a, over } = event;
    if (over && a.id !== over.id) {
      reorderTasks(a.id, over.id);
    }
  };

  if (active.length === 0 && completed.length === 0) {
    return <EmptyState type="no-tasks" />;
  }

  return (
    <div className="task-list">
      <DndContext
        sensors={sensors}
        collisionDetection={closestCenter}
        onDragEnd={handleDragEnd}
      >
        <SortableContext
          items={active.map(t => t.id)}
          strategy={verticalListSortingStrategy}
        >
          <div className="task-list-active">
            <AnimatePresence mode="popLayout">
              {active.map(task => (
                <TaskItem key={task.id} task={task} />
              ))}
            </AnimatePresence>
          </div>
        </SortableContext>
      </DndContext>

      {completed.length > 0 && (
        <div className="task-list-completed">
          <div className="task-list-section-header">
            <span className="text-caption">Completed · {completed.length}</span>
          </div>
          <AnimatePresence>
            {completed.map(task => (
              <TaskItem key={task.id} task={task} />
            ))}
          </AnimatePresence>
        </div>
      )}
    </div>
  );
}
