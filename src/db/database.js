import Dexie from 'dexie';

export const db = new Dexie('DriftDB');

db.version(1).stores({
  tasks: '++id, title, listId, priority, completed, dueDate, order, createdAt, updatedAt',
  lists: '++id, name, order',
  settings: 'key',
});

// Seed default list
db.on('populate', () => {
  db.lists.add({ name: 'Personal', color: '#E5A64E', icon: '📌', order: 0 });
  db.lists.add({ name: 'Work', color: '#7EB89B', icon: '💼', order: 1 });
});

export default db;
