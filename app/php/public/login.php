<?php
$titulo = "Inicia tu sesión";

require_once 'includes/header.php';
?>

<main class="login">

    <h1>CyberMonitor</h1>
    <h2>Iniciar sesión</h2>
    <form method="POST">

        <div class="form-group">
            <label for="username">Usuario</label>
            <input
                type="text"
                id="username"
                name="username"
                autocomplete="username"
                required
            >
        </div>

        <div class="form-group">
            <label for="password">Contraseña</label>
            <input
                type="password"
                id="password"
                name="password"
                autocomplete="current-password"
                required
            >
        </div>
        <button type="submit" disabled>Iniciar sesión</button>
    </form>
</main>

<?php
require_once 'includes/footer.php';
?>