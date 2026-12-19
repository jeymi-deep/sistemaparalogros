<?php
// Copia este archivo como config.php y llena tus datos.
// config.php NO se sube a git (está en .gitignore).
return [
    'db_host'      => 'localhost',
    'db_puerto'    => 3306,
    'db_nombre'    => 'codecube',   // en el hosting suele llevar prefijo: usuario_codecube
    'db_usuario'   => 'root',       // en el hosting: el usuario MySQL que creaste
    'db_clave'     => '',
    'app_url'      => 'http://localhost:8000',
    'app_debug'    => true,         // ponlo en false en el hosting
    'zona_horaria' => 'America/Mexico_City',
];
