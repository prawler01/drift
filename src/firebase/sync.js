import {
  collection, doc, setDoc, deleteDoc, onSnapshot, query, writeBatch, getDocs
} from 'firebase/firestore';
import { firestore } from './config';
import db from '../db/database';

let unsubscribeTasks = null;
let unsubscribeLists = null;
let isSyncing = false;

export function startSync(userId, onSyncUpdated = null) {
  if (!userId) return;
  isSyncing = true;

  // Sync tasks
  const tasksRef = collection(firestore, 'users', userId, 'tasks');
  unsubscribeTasks = onSnapshot(tasksRef, async (snapshot) => {
    if (!isSyncing) return;
    const remoteTasks = [];
    snapshot.forEach(doc => {
      remoteTasks.push({ ...doc.data(), id: parseInt(doc.id) || doc.id });
    });

    // Merge: remote wins for now (last-write-wins via updatedAt)
    for (const remote of remoteTasks) {
      const local = await db.tasks.get(remote.id);
      if (!local || new Date(remote.updatedAt) > new Date(local.updatedAt)) {
        await db.tasks.put(remote);
      }
    }
    
    if (onSyncUpdated) onSyncUpdated();
  });

  // Sync lists
  const listsRef = collection(firestore, 'users', userId, 'lists');
  unsubscribeLists = onSnapshot(listsRef, async (snapshot) => {
    if (!isSyncing) return;
    // Collect all promises
    const promises = snapshot.docs.map(async (docSnap) => {
      const remote = { ...docSnap.data(), id: parseInt(docSnap.id) || docSnap.id };
      await db.lists.put(remote);
    });
    
    await Promise.all(promises);
    if (onSyncUpdated) onSyncUpdated();
  });
}

export function stopSync() {
  isSyncing = false;
  if (unsubscribeTasks) unsubscribeTasks();
  if (unsubscribeLists) unsubscribeLists();
}

export async function pushLocalToCloud(userId) {
  if (!userId) return;

  const tasks = await db.tasks.toArray();
  const lists = await db.lists.toArray();

  const batch = writeBatch(firestore);

  for (const task of tasks) {
    const ref = doc(firestore, 'users', userId, 'tasks', String(task.id));
    batch.set(ref, { ...task });
  }

  for (const list of lists) {
    const ref = doc(firestore, 'users', userId, 'lists', String(list.id));
    batch.set(ref, { ...list });
  }

  await batch.commit();
}

export async function syncTaskToCloud(userId, task) {
  if (!userId || !isSyncing) return;
  const ref = doc(firestore, 'users', userId, 'tasks', String(task.id));
  await setDoc(ref, { ...task });
}

export async function deleteTaskFromCloud(userId, taskId) {
  if (!userId || !isSyncing) return;
  const ref = doc(firestore, 'users', userId, 'tasks', String(taskId));
  await deleteDoc(ref);
}

export async function syncListToCloud(userId, list) {
  if (!userId || !isSyncing) return;
  const ref = doc(firestore, 'users', userId, 'lists', String(list.id));
  await setDoc(ref, { ...list });
}

export async function deleteListFromCloud(userId, listId) {
  if (!userId || !isSyncing) return;
  const ref = doc(firestore, 'users', userId, 'lists', String(listId));
  await deleteDoc(ref);
}
