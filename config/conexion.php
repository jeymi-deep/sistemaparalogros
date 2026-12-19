<?php
// Conexión a MySQL con PDO. Uso: $pdo = db();  y  config('app_url');

function config(?string $clave = null)
{
    static $cfg = null;
    if ($cfg === null) {
        $ruta = __DIR__ . '/config.php';
        if (!is_file($ruta)) {
            http_response_code(500);
            exit('Falta config/config.php. Copia config.example.php como config.php.');
        }
        $cfg = require $ruta;
        date_default_timezone_set($cfg['zona_horaria'] ?? 'America/Mexico_City');
    }
    return $clave === null ? $cfg : ($cfg[$clave] ?? null);
}

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $dsn = sprintf(
            'mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4',
            config('db_host'),
            config('db_puerto') ?? 3306,
            config('db_nombre')
        );
        try {
            $pdo = new PDO($dsn, config('db_usuario'), config('db_clave'), [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]);
            // Misma zona horaria en PHP y en MySQL (importa para rachas y días)
            $pdo->exec("SET time_zone = '" . date('P') . "'");
        } catch (PDOException $e) {
            error_log('CodeCube DB: ' . $e->getMessage());
            http_response_code(500);
            exit(config('app_debug')
                ? 'Error de base de datos: ' . $e->getMessage()
                : 'Servicio no disponible, intenta más tarde.');
        }
    }
    return $pdo;
}
