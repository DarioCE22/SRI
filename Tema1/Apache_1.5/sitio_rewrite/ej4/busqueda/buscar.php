<?php
// Redirige a la página de búsqueda de Google con el parámetro recibido en "id"
if (isset($_GET["id"]) && $_GET["id"] !== "") {
    header("Location: https://www.google.com/search?q=" . urlencode($_GET["id"]));
} else {
    echo "Falta el parámetro id";
}
