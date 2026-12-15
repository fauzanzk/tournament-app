const express = require("express");
const cors = require("cors");
require("dotenv").config();

const pool = require("./config/db");
const tournamentsRouter = require("./routes/tournaments");
const participantsRouter = require("./routes/participants");
const matchesRouter = require("./routes/matches");
const authRouter = require("./routes/auth");

const app = express();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.get("/api/health", async (req, res) => {
  try {
    await pool.query("SELECT 1");
    res.json({ status: "ok", db: "connected" });
  } catch (err) {
    res.status(500).json({ status: "error", db: "disconnected" });
  }
});

app.use("/api/tournaments/:tournamentId/participants", participantsRouter);
app.use("/api/tournaments", tournamentsRouter);
app.use("/api/matches", matchesRouter);
app.use("/api/auth", authRouter);

app.listen(port, () => {
  console.log(`Tourney Maker API running on http://localhost:${port}`);
});
