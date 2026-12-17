-- CodeCube · schema.sql (MySQL / MariaDB, InnoDB, utf8mb4)
-- Se importa DENTRO de una base ya creada y seleccionada en phpMyAdmin.
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE usuarios (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  alias VARCHAR(30) NOT NULL UNIQUE,
  correo VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  rol ENUM('usuario','admin') NOT NULL DEFAULT 'usuario',
  correo_verificado TINYINT(1) NOT NULL DEFAULT 0,
  token_verificacion VARCHAR(64) NULL,
  token_recuperacion VARCHAR(64) NULL,
  token_recuperacion_expira DATETIME NULL,
  pase TINYINT(1) NOT NULL DEFAULT 0,
  acabado ENUM('clasico','metal','neon') NOT NULL DEFAULT 'clasico',
  racha INT UNSIGNED NOT NULL DEFAULT 0,
  mejor_racha INT UNSIGNED NOT NULL DEFAULT 0,
  hielos TINYINT UNSIGNED NOT NULL DEFAULT 0,          -- máximo 2, se valida en rachas.php
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE objetivos (               -- las 6 caras del cubo
  id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  clave CHAR(3) NOT NULL UNIQUE,
  nombre VARCHAR(30) NOT NULL,
  color CHAR(7) NOT NULL,
  orden TINYINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE temporadas (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  numero INT UNSIGNED NOT NULL UNIQUE,
  nombre VARCHAR(40) NOT NULL,
  inicio DATE NOT NULL,
  fin DATE NOT NULL,
  estado ENUM('activa','cerrada') NOT NULL DEFAULT 'activa'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE retos (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  titulo VARCHAR(120) NOT NULL,
  como_hacerlo TEXT NOT NULL,
  evidencia_valida VARCHAR(255) NOT NULL,
  minutos SMALLINT UNSIGNED NOT NULL DEFAULT 10,
  objetivo_id TINYINT UNSIGNED NOT NULL,
  tipo ENUM('diario','amigo','admin') NOT NULL,
  puntos SMALLINT UNSIGNED NOT NULL,              -- diario 10/5, amigo 5/10/15, admin libre
  otorga_hielo TINYINT(1) NOT NULL DEFAULT 0,
  creador_id INT UNSIGNED NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (objetivo_id) REFERENCES objetivos(id),
  FOREIGN KEY (creador_id) REFERENCES usuarios(id) ON DELETE SET NULL,
  INDEX (tipo, activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE entregas (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  reto_id INT UNSIGNED NOT NULL,
  usuario_id INT UNSIGNED NOT NULL,
  temporada_id INT UNSIGNED NOT NULL,
  fecha DATE NOT NULL,                             -- día de la entrega (retos diarios se repiten)
  estado ENUM('enviada','confirmada','rechazada','anulada') NOT NULL DEFAULT 'enviada',
  nota TEXT NULL,
  archivo VARCHAR(255) NULL,
  motivo_rechazo VARCHAR(255) NULL,
  dio_pieza TINYINT(1) NOT NULL DEFAULT 0,         -- sirve para el tope diario de piezas
  enviada_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  confirmada_en DATETIME NULL,                     -- hora que cuenta para el desempate
  revisada_por INT UNSIGNED NULL,
  UNIQUE KEY uq_entrega (reto_id, usuario_id, fecha),  -- anular y reenviar reutiliza la misma fila
  FOREIGN KEY (reto_id) REFERENCES retos(id),
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  FOREIGN KEY (temporada_id) REFERENCES temporadas(id),
  FOREIGN KEY (revisada_por) REFERENCES usuarios(id) ON DELETE SET NULL,
  INDEX (estado, enviada_en),
  INDEX (usuario_id, confirmada_en)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE comentarios (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  entrega_id INT UNSIGNED NOT NULL,
  usuario_id INT UNSIGNED NOT NULL,
  texto VARCHAR(500) NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (entrega_id) REFERENCES entregas(id) ON DELETE CASCADE,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  INDEX (entrega_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE puntos_log (                -- los puntos son un registro, no una columna
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NOT NULL,
  entrega_id INT UNSIGNED NULL,
  temporada_id INT UNSIGNED NOT NULL,
  origen ENUM('reto_diario','reto_amigo','reto_admin','creador','ajuste') NOT NULL,
  puntos INT NOT NULL,
  semana_inicio DATE NOT NULL,                      -- lunes de esa semana (tope de creador y tabla semanal)
  confirmado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  FOREIGN KEY (entrega_id) REFERENCES entregas(id) ON DELETE SET NULL,
  FOREIGN KEY (temporada_id) REFERENCES temporadas(id),
  INDEX (usuario_id, temporada_id),
  INDEX (usuario_id, origen, semana_inicio),
  INDEX (semana_inicio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE dias (                      -- una fila por usuario y día: cumplido, hielo o fallado
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NOT NULL,
  fecha DATE NOT NULL,
  estado ENUM('cumplido','hielo','fallado') NOT NULL,
  UNIQUE KEY uq_dia (usuario_id, fecha),
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE cubo_temporada (            -- un cubo por usuario y temporada
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NOT NULL,
  temporada_id INT UNSIGNED NOT NULL,
  tamano TINYINT UNSIGNED NOT NULL DEFAULT 2,       -- 2 = 2x2, 3 = 3x3
  completado TINYINT(1) NOT NULL DEFAULT 0,
  UNIQUE KEY uq_cubo (usuario_id, temporada_id),
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  FOREIGN KEY (temporada_id) REFERENCES temporadas(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE cubo_piezas (               -- piezas llenas por cara
  cubo_id INT UNSIGNED NOT NULL,
  objetivo_id TINYINT UNSIGNED NOT NULL,
  piezas TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (cubo_id, objetivo_id),
  FOREIGN KEY (cubo_id) REFERENCES cubo_temporada(id) ON DELETE CASCADE,
  FOREIGN KEY (objetivo_id) REFERENCES objetivos(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE insignias (
  id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  clave VARCHAR(30) NOT NULL UNIQUE,
  nombre VARCHAR(40) NOT NULL,
  color CHAR(7) NOT NULL,
  descripcion VARCHAR(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE usuario_insignias (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NOT NULL,
  insignia_id SMALLINT UNSIGNED NOT NULL,
  obtenida_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_ui (usuario_id, insignia_id),
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  FOREIGN KEY (insignia_id) REFERENCES insignias(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE frases (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NOT NULL,
  texto VARCHAR(400) NOT NULL,
  autor VARCHAR(80) NULL,
  obra VARCHAR(120) NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE recetas (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NOT NULL,
  titulo VARCHAR(100) NOT NULL,
  minutos SMALLINT UNSIGNED NOT NULL,
  categoria ENUM('rapida','antojo','sin_estufa','economica') NOT NULL DEFAULT 'rapida',
  ingredientes TEXT NOT NULL,
  pasos TEXT NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE avisos (                    -- "Ana completó su cubo", "Luis llegó a 7 días"
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NOT NULL,
  texto VARCHAR(160) NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  INDEX (creado_en)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE intentos_login (            -- freno a la fuerza bruta
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  correo VARCHAR(120) NOT NULL,
  ip VARCHAR(45) NOT NULL,
  exitoso TINYINT(1) NOT NULL DEFAULT 0,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX (correo, creado_en),
  INDEX (ip, creado_en)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;
