import { useEffect, useState } from 'react';
import Sidebar from './components/layout/Sidebar';
import MainPanel from './components/layout/MainPanel';
import TaskEditor from './components/tasks/TaskEditor';
import ToastContainer from './components/feedback/Toast';
import ConfettiManager from './components/feedback/ConfettiManager';
import useTaskStore from './store/taskStore';
import useUIStore from './store/uiStore';
import useOnlineStatus from './hooks/useOnlineStatus';
import useKeyboard from './hooks/useKeyboard';
import { onAuthChange } from './firebase/auth';
import { startSync, stopSync, pushLocalToCloud } from './firebase/sync';
import './App.css';

export default function App() {
  const { loadTasks } = useTaskStore();
  const { initTheme } = useUIStore();
  const [user, setUser] = useState(null);
  const [appReady, setAppReady] = useState(false);

  // Online status
  useOnlineStatus();

  // Keyboard shortcuts
  useKeyboard();

  // Init
  useEffect(() => {
    initTheme();
    loadTasks().then(() => setAppReady(true));

    // Request notification permission
    if ('Notification' in window && Notification.permission === 'default') {
      setTimeout(() => {
        Notification.requestPermission();
      }, 5000);
    }
  }, []);

  // Auth listener
  useEffect(() => {
    const unsub = onAuthChange(async (firebaseUser) => {
      setUser(firebaseUser);
      if (firebaseUser) {
        // Push local data to cloud on first sign-in
        await pushLocalToCloud(firebaseUser.uid);
        startSync(firebaseUser.uid, loadTasks);
      } else {
        stopSync();
      }
    });
    return () => unsub();
  }, []);

  if (!appReady) {
    return (
      <div className="app-loading">
        <div className="app-loading-inner">
          <span className="app-loading-brand">Drift</span>
          <div className="app-loading-spinner" />
        </div>
      </div>
    );
  }

  return (
    <div className="app-layout">
      <Sidebar user={user} />
      <div className="main-content">
        <MainPanel />
      </div>
      <TaskEditor />
      <ToastContainer />
      <ConfettiManager />
    </div>
  );
}
