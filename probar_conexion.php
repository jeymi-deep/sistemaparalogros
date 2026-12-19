<?php
// TEMPORAL: solo para probar. BÓRRALO antes de subir al hosting.
header('Content-Type: text/plain; charset=utf-8');
require __DIR__ . '/config/conexion.php';
$n = db()->query('SELECT COUNT(*) FROM objetivos')->fetchColumn();
echo "Conexión OK. Objetivos en la base: $n (deben ser 6)\n";
