import { useEffect } from 'react';
import useUIStore from '../store/uiStore';

export default function useKeyboard() {
  const openTaskEditor = useUIStore(s => s.openTaskEditor);
  const taskEditorOpen = useUIStore(s => s.taskEditorOpen);

  useEffect(() => {
    const handler = (e) => {
      // Ignore if typing in an input
      if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA' || e.target.isContentEditable) return;
      if (taskEditorOpen) return;

      if (e.key === 'n' || e.key === 'N') {
        e.preventDefault();
        openTaskEditor();
      }
    };

    window.addEventListener('keydown', handler);
    return () => window.removeEventListener('keydown', handler);
  }, [taskEditorOpen, openTaskEditor]);
}
