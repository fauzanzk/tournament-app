const express = require("express");
const bcrypt = require("bcryptjs");
const db = require("../config/db"); // sesuaikan dengan koneksi mysql2/promise kamu

const router = express.Router();

// POST /api/auth/register
router.post("/register", async (req, res) => {
  try {
    const { name, email, password } = req.body;
    if (!name?.trim() || !email?.trim() || !password) {
      return res
        .status(400)
        .json({ message: "Nama, email, dan password wajib diisi." });
    }

    const cleanEmail = email.trim().toLowerCase();
    const [existing] = await db.query("SELECT id FROM users WHERE email = ?", [
      cleanEmail,
    ]);
    if (existing.length > 0) {
      return res.status(409).json({ message: "Email sudah terdaftar." });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const [result] = await db.query(
      "INSERT INTO users (name, email, password_hash) VALUES (?, ?, ?)",
      [name.trim(), cleanEmail, passwordHash],
    );

    return res.status(201).json({
      user: {
        id: String(result.insertId),
        name: name.trim(),
        email: cleanEmail,
      },
    });
  } catch (err) {
    console.error("Register error:", err);
    return res.status(500).json({ message: "Terjadi kesalahan pada server." });
  }
});

// POST /api/auth/login
router.post("/login", async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email?.trim() || !password) {
      return res
        .status(400)
        .json({ message: "Email dan password wajib diisi." });
    }

    const cleanEmail = email.trim().toLowerCase();
    const [rows] = await db.query(
      "SELECT id, name, email, password_hash FROM users WHERE email = ?",
      [cleanEmail],
    );

    if (rows.length === 0) {
      return res.status(401).json({ message: "Email atau password salah." });
    }

    const account = rows[0];
    const isValid = await bcrypt.compare(password, account.password_hash);
    if (!isValid) {
      return res.status(401).json({ message: "Email atau password salah." });
    }

    return res.json({
      user: {
        id: String(account.id),
        name: account.name,
        email: account.email,
      },
    });
  } catch (err) {
    console.error("Login error:", err);
    return res.status(500).json({ message: "Terjadi kesalahan pada server." });
  }
});

module.exports = router;
