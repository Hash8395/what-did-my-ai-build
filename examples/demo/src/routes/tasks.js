const express = require("express");
const db = require("../db");

const router = express.Router();

router.get("/", (_req, res) => {
  res.json(db.list());
});

router.post("/", (req, res) => {
  const title = typeof req.body.title === "string" ? req.body.title.trim() : "";
  if (!title) {
    return res.status(400).json({ error: "title is required" });
  }
  res.status(201).json(db.create(title));
});

router.patch("/:id/done", (req, res) => {
  const task = db.setDone(req.params.id, req.body.done !== false);
  if (!task) return res.status(404).json({ error: "not found" });
  res.json(task);
});

// TODO: add confirmation and audit log before exposing delete
router.delete("/:id", (req, res) => {
  const removed = db.remove(req.params.id);
  if (!removed) return res.status(404).json({ error: "not found" });
  res.status(204).end();
});

// CSV export. Escaping is naive: titles are user input.
router.get("/export.csv", (_req, res) => {
  const rows = db.list().map((t) => `${t.id},"${t.title}",${t.done}`);
  const csv = ["id,title,done", ...rows].join("\n");
  res.type("text/csv").send(csv);
});

module.exports = router;
