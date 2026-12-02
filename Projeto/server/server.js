require("dotenv").config();
const express = require("express");
const mysql = require("mysql2/promise");
const bcrypt = require("bcrypt");
const cors = require("cors");

const app = express();
const PORT = process.env.PORT || 3001;
const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
});

pool.getConnection()
  .then((conn) => {
    console.log("MySQL conectado!");
    conn.release();
  })
  .catch((err) => console.error("Falha ao conectar no MySQL:", err.message));

app.use(cors());
app.use(express.json());

const buscarUsuario = async (email) => {
  const [rows] = await pool.query(
    "SELECT id, nome, email, senha_hash FROM usuarios WHERE email = ?",
    [email.trim().toLowerCase()]
  );
  return rows[0];
};

app.post("/api/cadastro", async (req, res) => {
  try {
    const { nome, email, senha } = req.body;
    if (!nome || !email || !senha) {
      return res.status(400).json({ ok: false, mensagem: "Preencha nome, e-mail e senha." });
    }
    if (await buscarUsuario(email)) {
      return res.status(409).json({ ok: false, mensagem: "E-mail já cadastrado." });
    }

    const senhaHash = await bcrypt.hash(senha, 10);
    const emailLimpo = email.trim().toLowerCase();
    const [r] = await pool.query(
      "INSERT INTO usuarios (nome, email, senha_hash) VALUES (?, ?, ?)",
      [nome.trim(), emailLimpo, senhaHash]
    );

    res.status(201).json({ ok: true, mensagem: "Cadastrado com sucesso!", usuario: { id: r.insertId, nome: nome.trim(), email: emailLimpo } });
  } catch (err) {
    console.error(err);
    res.status(500).json({ ok: false, mensagem: "Erro interno no servidor." });
  }
});

app.post("/api/login", async (req, res) => {
  try {
    const { email, senha } = req.body;
    const usuario = email && senha ? await buscarUsuario(email) : null;
    if (!usuario || !(await bcrypt.compare(senha, usuario.senha_hash))) {
      return res.status(401).json({ ok: false, mensagem: "E-mail ou senha inválidos." });
    }

    res.json({ ok: true, mensagem: "Login realizado!", usuario: { id: usuario.id, nome: usuario.nome, email: usuario.email } });
  } catch (err) {
    console.error(err);
    res.status(500).json({ ok: false, mensagem: "Erro interno no servidor." });
  }
});

app.get("/api/jogos", async (req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT id, nome, categoria, descricao, preco, imagem, imagem_fundo FROM jogos ORDER BY nome asc"
    );
    res.json({ok: true, jogos: rows});
  } catch (err) {
    console.error(err);
    res.status(500).json({ok: false, mensagem: "Erro ao buscar jogos no Banco"});
  }
});

const path = require("path");

app.post("/api/comprar", async (req, res) => {
  try {
    const { usuarioId, jogoIds } = req.body;

    if (!usuarioId || !Array.isArray(jogoIds) || jogoIds.length === 0) {
      return res.status(400).json({
        ok: false,
        mensagem: "Dados inválidos."
      });
    }

    const idsUnicos = [...new Set(jogoIds)];

    const placeholders = idsUnicos.map(() => "?").join(",");

    const [jaTem] = await pool.query(
      `SELECT jogo_id
       FROM pedidos
       WHERE usuario_id = ?
       AND status = 'comprado'
       AND jogo_id IN (${placeholders})`,
      [usuarioId, ...idsUnicos]
    );

    if (jaTem.length > 0) {
      return res.status(409).json({
        ok: false,
        mensagem: "Você já possui algum desses jogos."
      });
    }

    for (const jogoId of idsUnicos) {
      await pool.query(
        `INSERT INTO pedidos (usuario_id, jogo_id, status)
         VALUES (?, ?, 'comprado')`,
        [usuarioId, jogoId]
      );
    }

    res.json({
      ok: true,
      mensagem: "Compra realizada!"
    });

  } catch (err) {
    console.error(err);

    res.status(500).json({
      ok: false,
      mensagem: "Erro ao finalizar a compra."
    });
  }
});

app.get("/api/biblioteca/:usuarioId", async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT j.id, j.nome, j.categoria, j.descricao, j.preco, j.imagem, j.imagem_fundo
       FROM pedidos p
       JOIN jogos j ON j.id = p.jogo_id
       WHERE p.usuario_id = ? AND p.status = 'comprado'
       ORDER BY p.data_pedido DESC`,
      [req.params.usuarioId]
    );
    res.json({ ok: true, jogos: rows });
  } catch (err) {
    console.error(err);
    res.status(500).json({ ok: false, mensagem: "Erro ao buscar biblioteca." });
  }
});

// Arquivos estáticos (HTML, CSS e JS)
app.use(express.static(path.join(__dirname,"..", "paginas")));

// Imagens
app.use("/images", express.static(path.join(__dirname,"..", "images")));

// Página inicial
app.get("/", (req, res) => {
    res.sendFile(path.join(__dirname, "..","paginas", "Login.Html"));
});


app.listen(PORT, () => console.log(`http://localhost:${PORT}`));