import { useEffect, useState } from 'react';
import useUIStore from '../store/uiStore';

export default function useOnlineStatus() {
  const { setOnline, addToast } = useUIStore();
  const [wasOffline, setWasOffline] = useState(false);

  useEffect(() => {
    const handleOnline = () => {
      setOnline(true);
      if (wasOffline) {
        addToast({ message: 'Back online ✓', type: 'success' });
      }
      setWasOffline(false);
    };

    const handleOffline = () => {
      setOnline(false);
      setWasOffline(true);
      addToast({ message: 'Offline — changes saved locally', type: 'warning', duration: 5000 });
    };

    window.addEventListener('online', handleOnline);
    window.addEventListener('offline', handleOffline);

    return () => {
      window.removeEventListener('online', handleOnline);
      window.removeEventListener('offline', handleOffline);
    };
  }, [wasOffline]);

  return useUIStore(s => s.isOnline);
}
