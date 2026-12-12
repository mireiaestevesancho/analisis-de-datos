-- Base de datos D1 de la academia (Cloudflare)
CREATE TABLE IF NOT EXISTS usuarios (
  id        TEXT PRIMARY KEY,          -- "sub" de Google (identificador estable)
  email     TEXT NOT NULL,
  nombre    TEXT,
  foto      TEXT,
  creado    INTEGER NOT NULL,
  ultimo    INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS sesiones (
  token     TEXT PRIMARY KEY,          -- hash SHA-256 del token de la cookie
  usuario   TEXT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  caduca    INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS sesiones_usuario ON sesiones(usuario);
CREATE TABLE IF NOT EXISTS progreso (
  usuario      TEXT PRIMARY KEY REFERENCES usuarios(id) ON DELETE CASCADE,
  datos        TEXT NOT NULL,          -- JSON del progreso (preguntas, apartados, simulacros)
  actualizado  INTEGER NOT NULL
);
