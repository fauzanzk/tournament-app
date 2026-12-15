const express = require("express");
const router = express.Router();
const pool = require("../config/db");

function mapTournamentRow(row) {
  return {
    id: row.id,
    name: row.name,
    category: row.category,
    format: row.format,
    isLive: Boolean(row.is_live),
    liveStreamUrl: row.live_stream_url,
    scheduleInfo: row.schedule_info,
    detailInfo: row.detail_info,
  };
}

// GET /api/tournaments
router.get("/", async (req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT * FROM tournaments ORDER BY created_at DESC",
    );
    res.json(rows.map(mapTournamentRow));
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal mengambil data turnamen" });
  }
});

// POST /api/tournaments
router.post("/", async (req, res) => {
  try {
    const {
      id,
      name,
      category,
      format,
      isLive = false,
      liveStreamUrl = null,
      scheduleInfo = "",
      detailInfo = "",
    } = req.body;

    if (!id || !name || !category || !format) {
      return res
        .status(400)
        .json({ message: "id, name, category, dan format wajib diisi" });
    }

    await pool.query(
      `INSERT INTO tournaments
        (id, name, category, format, is_live, live_stream_url, schedule_info, detail_info)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        id,
        name,
        category,
        format,
        Boolean(isLive),
        liveStreamUrl,
        scheduleInfo,
        detailInfo,
      ],
    );

    res.status(201).json({
      id,
      name,
      category,
      format,
      isLive: Boolean(isLive),
      liveStreamUrl,
      scheduleInfo,
      detailInfo,
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal menambah turnamen" });
  }
});

// PUT /api/tournaments/:id
router.put("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const {
      name,
      category,
      format,
      isLive = false,
      liveStreamUrl = null,
      scheduleInfo = "",
      detailInfo = "",
    } = req.body;

    const [result] = await pool.query(
      `UPDATE tournaments
       SET name = ?, category = ?, format = ?, is_live = ?,
           live_stream_url = ?, schedule_info = ?, detail_info = ?
       WHERE id = ?`,
      [
        name,
        category,
        format,
        Boolean(isLive),
        liveStreamUrl,
        scheduleInfo,
        detailInfo,
        id,
      ],
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Turnamen tidak ditemukan" });
    }

    res.json({
      id,
      name,
      category,
      format,
      isLive: Boolean(isLive),
      liveStreamUrl,
      scheduleInfo,
      detailInfo,
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal memperbarui turnamen" });
  }
});

// DELETE /api/tournaments/:id
router.delete("/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const [result] = await pool.query("DELETE FROM tournaments WHERE id = ?", [
      id,
    ]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Turnamen tidak ditemukan" });
    }

    res.json({ message: "Turnamen berhasil dihapus" });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Gagal menghapus turnamen" });
  }
});

module.exports = router;
