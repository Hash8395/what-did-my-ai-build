const express = require("express");
const tasks = require("./routes/tasks");

const app = express();
app.use(express.json());

app.get("/health", (_req, res) => res.json({ ok: true }));
app.use("/tasks", tasks);

const port = process.env.PORT || 3000;

if (require.main === module) {
  app.listen(port, () => {
    console.log(`tasklite listening on ${port}`);
  });
}

module.exports = app;
