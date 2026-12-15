const express = require("express");
const crypto = require("crypto");
const router = express.Router({ mergeParams: true });
const pool = require("../config/db");

// GET /api/tournaments/:tournamentId/participants
router.get("/", async (req, res) => {
  const { tournamentId } = req.params;
  try {
    const [rows] = await pool.query(
      `SELECT id, tournament_id AS tournamentId, name, created_at
       FROM tournament_participants
       WHERE tournament_id = ?
       ORDER BY created_at ASC, name ASC`,
      [tournamentId],
    );
    return res.json(rows);
  } catch (err) {
    console.error("GET participants error:", err);
    return res.status(500).json({ message: "Gagal memuat peserta turnamen." });
  }
});

// POST /api/tournaments/:tournamentId/participants
router.post("/", async (req, res) => {
  const { tournamentId } = req.params;
  const rawNames = Array.isArray(req.body?.names)
    ? req.body.names
    : req.body?.name != null
      ? [req.body.name]
      : [];

  const cleanedNames = [
    ...new Set(
      rawNames
        .map((n) => (typeof n === "string" ? n.trim() : ""))
        .filter((n) => n.length > 0),
    ),
  ];

  if (cleanedNames.length === 0) {
    return res
      .status(400)
      .json({ message: "Nama peserta wajib diisi minimal satu." });
  }

  try {
    const [tournaments] = await pool.query(
      "SELECT id FROM tournaments WHERE id = ? LIMIT 1",
      [tournamentId],
    );
    if (tournaments.length === 0) {
      return res.status(404).json({ message: "Turnamen tidak ditemukan." });
    }

    for (const name of cleanedNames) {
      const id = crypto.randomUUID
        ? crypto.randomUUID()
        : `${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;

      await pool.query(
        `INSERT IGNORE INTO tournament_participants (id, tournament_id, name)
         VALUES (?, ?, ?)`,
        [id, tournamentId, name],
      );
    }

    const [rows] = await pool.query(
      `SELECT id, tournament_id AS tournamentId, name, created_at
       FROM tournament_participants
       WHERE tournament_id = ?
       ORDER BY created_at ASC, name ASC`,
      [tournamentId],
    );

    return res.status(201).json(rows);
  } catch (err) {
    console.error("POST participants error:", err);
    return res
      .status(500)
      .json({ message: "Gagal menambah peserta turnamen." });
  }
});

// DELETE /api/tournaments/:tournamentId/participants/:participantId
router.delete("/:participantId", async (req, res) => {
  const { tournamentId, participantId } = req.params;
  try {
    const [result] = await pool.query(
      `DELETE FROM tournament_participants
       WHERE id = ? AND tournament_id = ?`,
      [participantId, tournamentId],
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Peserta tidak ditemukan." });
    }

    return res.json({ message: "Peserta berhasil dihapus." });
  } catch (err) {
    console.error("DELETE participant error:", err);
    return res
      .status(500)
      .json({ message: "Gagal menghapus peserta turnamen." });
  }
});

module.exports = router;
