import { useEffect } from 'react';
import confetti from 'canvas-confetti';

export default function ConfettiManager() {
  useEffect(() => {
    const handleConfetti = () => {
      // Multiple bursts for a satisfying effect
      const defaults = {
        spread: 60,
        ticks: 80,
        gravity: 1.2,
        decay: 0.94,
        startVelocity: 30,
        colors: ['#E5A64E', '#7EB89B', '#F5F0E8', '#D4943D', '#E5645A'],
      };

      confetti({
        ...defaults,
        particleCount: 30,
        origin: { x: 0.5, y: 0.6 },
      });

      setTimeout(() => {
        confetti({
          ...defaults,
          particleCount: 20,
          origin: { x: 0.4, y: 0.65 },
        });
      }, 100);

      setTimeout(() => {
        confetti({
          ...defaults,
          particleCount: 20,
          origin: { x: 0.6, y: 0.65 },
        });
      }, 200);
    };

    window.addEventListener('drift-confetti', handleConfetti);
    return () => window.removeEventListener('drift-confetti', handleConfetti);
  }, []);

  return null;
}
