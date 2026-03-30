import { create } from 'zustand';
import db from '../db/database';

const useUIStore = create((set, get) => ({
  theme: 'dark',
  sidebarOpen: false,
  taskEditorOpen: false,
  editingTask: null,
  saveStatus: 'saved', // 'saved' | 'saving' | 'offline'
  isOnline: navigator.onLine,
  toasts: [],
  quickAddOpen: false,
  smartAddOpen: false,
  settingsOpen: false,
  aiApiKey: '',

  // Theme
  toggleTheme: () => {
    const newTheme = get().theme === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', newTheme);
    localStorage.setItem('drift-theme', newTheme);
    set({ theme: newTheme });
  },

  initTheme: () => {
    const saved = localStorage.getItem('drift-theme') || 'dark';
    document.documentElement.setAttribute('data-theme', saved);
    set({ theme: saved });
  },

  // Sidebar
  setSidebarOpen: (open) => set({ sidebarOpen: open }),
  toggleSidebar: () => set(s => ({ sidebarOpen: !s.sidebarOpen })),

  // Task Editor
  openTaskEditor: (task = null) => set({ taskEditorOpen: true, editingTask: task }),
  closeTaskEditor: () => set({ taskEditorOpen: false, editingTask: null }),

  // Save status
  setSaveStatus: (status) => set({ saveStatus: status }),

  // Online status
  setOnline: (online) => set({ isOnline: online }),

  // Toasts
  addToast: (toast) => {
    const id = Date.now() + Math.random();
    const newToast = { id, ...toast };
    set(state => ({ toasts: [...state.toasts, newToast] }));
    setTimeout(() => {
      set(state => ({
        toasts: state.toasts.filter(t => t.id !== id),
      }));
    }, toast.duration || 3000);
    return id;
  },

  removeToast: (id) => {
    set(state => ({
      toasts: state.toasts.filter(t => t.id !== id),
    }));
  },

  // Quick add
  setQuickAddOpen: (open) => set({ quickAddOpen: open }),
  setSmartAddOpen: (open) => set({ smartAddOpen: open }),

  // Settings
  setSettingsOpen: (open) => set({ settingsOpen: open }),

  // AI Key
  setAiApiKey: (key) => {
    localStorage.setItem('drift-ai-key', key);
    set({ aiApiKey: key });
  },

  initAiKey: () => {
    const key = localStorage.getItem('drift-ai-key') || '';
    set({ aiApiKey: key });
  },
}));

export default useUIStore;
