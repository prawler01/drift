import { initializeApp } from 'firebase/app';
import { getFirestore } from 'firebase/firestore';
import { getAuth, GoogleAuthProvider } from 'firebase/auth';

const firebaseConfig = {
  apiKey: "AIzaSyALReRICVdya1TQLHU8VPPkm_oPMb6se9g",
  authDomain: "drift-1381e.firebaseapp.com",
  projectId: "drift-1381e",
  storageBucket: "drift-1381e.firebasestorage.app",
  messagingSenderId: "381843481626",
  appId: "1:381843481626:web:7b1e96d841cc3fce731da3",
  measurementId: "G-1CQWWXXYQM"
};

const app = initializeApp(firebaseConfig);
export const firestore = getFirestore(app);
export const auth = getAuth(app);
export const googleProvider = new GoogleAuthProvider();

export default app;
