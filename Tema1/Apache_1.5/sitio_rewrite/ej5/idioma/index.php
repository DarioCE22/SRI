<?php
// Versión antigua: traducía el mensaje con el parámetro lang
$msg = ["es" => "Bienvenido", "en" => "Welcome"];
echo $msg[$_GET["lang"] ?? "es"] ?? "Bienvenido";
