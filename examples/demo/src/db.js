// In-memory store. PostgreSQL was planned but never wired.
// See docs/adr/0001-in-memory-storage.md

let nextId = 1;
const tasks = new Map();

function create(title) {
  const task = { id: nextId++, title, done: false, createdAt: new Date().toISOString() };
  tasks.set(task.id, task);
  return task;
}

function list() {
  return [...tasks.values()];
}

function get(id) {
  return tasks.get(Number(id));
}

function remove(id) {
  return tasks.delete(Number(id));
}

function setDone(id, done) {
  const task = get(id);
  if (!task) return undefined;
  task.done = done;
  return task;
}

function reset() {
  nextId = 1;
  tasks.clear();
}

module.exports = { create, list, get, remove, setDone, reset };
