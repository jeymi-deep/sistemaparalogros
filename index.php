<?php
// Entrada de CodeCube: con sesión va a retos, sin sesión va a login.
require_once __DIR__ . '/includes/helpers.php';

$destino = usuario_actual() ? 'retos.php' : 'login.php';
$ruta = __DIR__ . '/' . $destino;

// Si la página destino ya existe y tiene contenido, redirige.
if (is_file($ruta) && filesize($ruta) > 0) {
    redirigir($destino);
}

// Modo desarrollo: el destino aún está vacío (no se ha construido ese paso).
$publica = true;
$titulo = 'Inicio';
include __DIR__ . '/includes/header.php';
?>
<h1>CodeCube</h1>
<div class="card">
  <p><b>Todavía no existe <?= e($destino) ?></b> (está vacío). Eso se construye en el siguiente paso.</p>
  <p class="muted">Mientras tanto puedes revisar estas páginas de prueba:</p>
  <a class="btn" href="<?= e(url('probar_diseno.php')) ?>">Ver el diseño</a>
  <a class="btn sec" style="margin-top:12px" href="<?= e(url('probar_conexion.php')) ?>">Probar la conexión</a>
</div>
<?php include __DIR__ . '/includes/footer.php'; ?>
