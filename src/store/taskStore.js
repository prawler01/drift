import { create } from 'zustand';
import db from '../db/database';
import { auth } from '../firebase/config';
import { syncTaskToCloud, syncListToCloud, deleteTaskFromCloud, deleteListFromCloud } from '../firebase/sync';

const useTaskStore = create((set, get) => ({
  tasks: [],
  lists: [],
  activeListId: null,
  streak: 0,
  completionCount: 0,
  lastCompletionDate: null,

  // Load
  loadTasks: async () => {
    const tasks = await db.tasks.orderBy('order').toArray();
    const lists = await db.lists.orderBy('order').toArray();
    set({ tasks, lists });
    get().calculateStreak();
  },

  // Task CRUD
  addTask: async (task) => {
    const maxOrder = await db.tasks.orderBy('order').last();
    const newTask = {
      ...task,
      completed: false,
      completedAt: null,
      order: (maxOrder?.order ?? -1) + 1,
      subtasks: task.subtasks || [],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };
    const id = await db.tasks.add(newTask);
    newTask.id = id;
    set(state => ({ tasks: [...state.tasks, newTask] }));
    syncTaskToCloud(auth.currentUser?.uid, newTask).catch(console.error);
    return newTask;
  },

  updateTask: async (id, changes) => {
    const updates = { ...changes, updatedAt: new Date().toISOString() };
    await db.tasks.update(id, updates);
    set(state => ({
      tasks: state.tasks.map(t => t.id === id ? { ...t, ...updates } : t),
    }));
    const updatedTask = get().tasks.find(t => t.id === id);
    if (updatedTask) syncTaskToCloud(auth.currentUser?.uid, updatedTask).catch(console.error);
  },

  deleteTask: async (id) => {
    await db.tasks.delete(id);
    set(state => ({
      tasks: state.tasks.filter(t => t.id !== id),
    }));
    deleteTaskFromCloud(auth.currentUser?.uid, id).catch(console.error);
  },

  completeTask: async (id) => {
    const task = get().tasks.find(t => t.id === id);
    if (!task) return;
    const completed = !task.completed;
    const updates = {
      completed,
      completedAt: completed ? new Date().toISOString() : null,
      updatedAt: new Date().toISOString(),
    };
    await db.tasks.update(id, updates);
    set(state => {
      const newTasks = state.tasks.map(t => t.id === id ? { ...t, ...updates } : t);
      const consecutiveCompletions = completed
        ? state.completionCount + 1
        : Math.max(0, state.completionCount - 1);
      return {
        tasks: newTasks,
        completionCount: consecutiveCompletions,
        lastCompletionDate: completed ? new Date().toISOString() : state.lastCompletionDate,
      };
    });
    if (completed) {
      get().calculateStreak();
    }
    
    const updatedTask = get().tasks.find(t => t.id === id);
    if (updatedTask) syncTaskToCloud(auth.currentUser?.uid, updatedTask).catch(console.error);
    
    return completed;
  },

  reorderTasks: async (activeId, overId) => {
    const tasks = [...get().tasks];
    const oldIndex = tasks.findIndex(t => t.id === activeId);
    const newIndex = tasks.findIndex(t => t.id === overId);
    if (oldIndex === -1 || newIndex === -1) return;

    const [moved] = tasks.splice(oldIndex, 1);
    tasks.splice(newIndex, 0, moved);

    const reordered = tasks.map((t, i) => ({ ...t, order: i }));
    set({ tasks: reordered });

    // Persist
    const tx = db.transaction('rw', db.tasks, async () => {
      for (const t of reordered) {
        await db.tasks.update(t.id, { order: t.order });
      }
    });
    await tx;
    
    const uid = auth.currentUser?.uid;
    if (uid) {
      for (const t of reordered) {
        syncTaskToCloud(uid, t).catch(console.error);
      }
    }
  },

  // Lists
  addList: async (list) => {
    const maxOrder = await db.lists.orderBy('order').last();
    const newList = {
      ...list,
      order: (maxOrder?.order ?? -1) + 1,
    };
    const id = await db.lists.add(newList);
    newList.id = id;
    set(state => ({ lists: [...state.lists, newList] }));
    syncListToCloud(auth.currentUser?.uid, newList).catch(console.error);
    return newList;
  },

  updateList: async (id, changes) => {
    await db.lists.update(id, changes);
    set(state => ({
      lists: state.lists.map(l => l.id === id ? { ...l, ...changes } : l),
    }));
    const updatedList = get().lists.find(l => l.id === id);
    if (updatedList) syncListToCloud(auth.currentUser?.uid, updatedList).catch(console.error);
  },

  deleteList: async (id) => {
    await db.lists.delete(id);
    await db.tasks.where({ listId: id }).delete();
    set(state => ({
      lists: state.lists.filter(l => l.id !== id),
      tasks: state.tasks.filter(t => t.listId !== id),
      activeListId: state.activeListId === id ? null : state.activeListId,
    }));
    deleteListFromCloud(auth.currentUser?.uid, id).catch(console.error);
  },

  setActiveList: (id) => set({ activeListId: id }),

  // Streak
  calculateStreak: async () => {
    const tasks = await db.tasks.where('completed').equals(1).toArray();
    if (tasks.length === 0) {
      set({ streak: 0 });
      return;
    }

    const completionDays = new Set(
      tasks
        .filter(t => t.completedAt)
        .map(t => new Date(t.completedAt).toDateString())
    );

    let streak = 0;
    const today = new Date();
    for (let i = 0; i < 365; i++) {
      const day = new Date(today);
      day.setDate(day.getDate() - i);
      if (completionDays.has(day.toDateString())) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    set({ streak });
  },

  // Filtered tasks
  getFilteredTasks: () => {
    const { tasks, activeListId } = get();
    let filtered = tasks;
    if (activeListId !== null) {
      filtered = filtered.filter(t => t.listId === activeListId);
    }
    return {
      active: filtered.filter(t => !t.completed).sort((a, b) => a.order - b.order),
      completed: filtered.filter(t => t.completed).sort((a, b) =>
        new Date(b.completedAt) - new Date(a.completedAt)
      ),
    };
  },
}));

export default useTaskStore;
