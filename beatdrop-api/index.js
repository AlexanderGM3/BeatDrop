const express = require("express");
const cors = require("cors");
const admin = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.cert(serviceAccount),
});

const db = getFirestore();

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
  res.send("API REST BeatDrop conectada a Firebase");
});

app.get("/api/usuarios", async (req, res) => {
  try {
    const snapshot = await db.collection("usuarios").get();

    const usuarios = snapshot.docs.map((doc) => ({
      id: doc.id,
      usuario: doc.data().usuario,
      correo: doc.data().correo,
      fechaRegistro: doc.data().fechaRegistro,
    }));

    res.json(usuarios);
  } catch (error) {
    res.status(500).json({
      mensaje: "Error al obtener usuarios",
      error: error.message,
    });
  }
});

const PORT = 3000;

app.listen(PORT, () => {
  console.log(`Servidor corriendo en http://localhost:${PORT}`);
});