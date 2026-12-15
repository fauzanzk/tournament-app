const express = require("express");
const router = express.Router();
const pool = require("../config/db");

function mapMatchRow(row) {
  return {
    id: row.id,
    tournamentId: row.tournament_id,
    roundLabel: row.round_label,
    playerA: row.player_a,
    playerB: row.player_b,
    scoreA: Number(row.score_a ?? 0),
    scoreB: Number(row.score_b ?? 0),
    isFinished: Boolean(row.is_finished),
  };
}

// GET /api/matches?tournamentId=xxx
router.get("/", async (req, res) => {
  try {
    const { tournamentId } = req.query;
    if (tournamentId) {
      const [rows] = await pool.query(
        "SELECT * FROM matches WHERE tournament_id = ? ORDER BY created_at ASC, id ASC",
        [tournamentId],
      );
      return res.json(rows.map(mapMatchRow));
    }

    const [rows] = await pool.query(
      "SELECT * FROM matches ORDER BY created_at ASC, id ASC",
    );
    res.json(rows.map(mapMatchRow));
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal mengambil data pertandingan" });
  }
});

// POST /api/matches
router.post("/", async (req, res) => {
  try {
    const {
      id,
      tournamentId,
      roundLabel,
      playerA,
      playerB,
      scoreA = 0,
      scoreB = 0,
      isFinished = false,
    } = req.body;

    if (!id || !tournamentId || !roundLabel || !playerA || !playerB) {
      return res.status(400).json({
        message:
          "id, tournamentId, roundLabel, playerA, dan playerB wajib diisi",
      });
    }

    await pool.query(
      `INSERT INTO matches
        (id, tournament_id, round_label, player_a, player_b, score_a, score_b, is_finished)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        id,
        tournamentId,
        roundLabel,
        playerA,
        playerB,
        Math.max(0, Number(scoreA) || 0),
        Math.max(0, Number(scoreB) || 0),
        Boolean(isFinished),
      ],
    );

    res.status(201).json({
      id,
      tournamentId,
      roundLabel,
      playerA,
      playerB,
      scoreA: Math.max(0, Number(scoreA) || 0),
      scoreB: Math.max(0, Number(scoreB) || 0),
      isFinished: Boolean(isFinished),
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal menambah pertandingan" });
  }
});

// PUT /api/matches/:id
router.put("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const {
      tournamentId,
      roundLabel,
      playerA,
      playerB,
      scoreA = 0,
      scoreB = 0,
      isFinished = false,
    } = req.body;

    const [result] = await pool.query(
      `UPDATE matches
       SET tournament_id = COALESCE(?, tournament_id),
           round_label = COALESCE(?, round_label),
           player_a = COALESCE(?, player_a),
           player_b = COALESCE(?, player_b),
           score_a = ?,
           score_b = ?,
           is_finished = ?
       WHERE id = ?`,
      [
        tournamentId ?? null,
        roundLabel ?? null,
        playerA ?? null,
        playerB ?? null,
        Math.max(0, Number(scoreA) || 0),
        Math.max(0, Number(scoreB) || 0),
        Boolean(isFinished),
        id,
      ],
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Pertandingan tidak ditemukan" });
    }

    const [rows] = await pool.query("SELECT * FROM matches WHERE id = ?", [id]);
    res.json(mapMatchRow(rows[0]));
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal memperbarui pertandingan" });
  }
});

// DELETE /api/matches/:id
router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const [result] = await pool.query("DELETE FROM matches WHERE id = ?", [id]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Pertandingan tidak ditemukan" });
    }

    res.json({ message: "Pertandingan berhasil dihapus" });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal menghapus pertandingan" });
  }
});

module.exports = router;
