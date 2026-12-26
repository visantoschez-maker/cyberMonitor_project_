<?php
$titulo = "Dashboard";

require_once 'includes/header.php';
require_once 'includes/sidebar.php';
?>

<main class="dashboard">

    <h1>Dashboard</h1>

    <section class="resumen">

        <article class="card">
            <h2>Servidores</h2>
            <p>5</p>
        </article>

        <article class="card">
            <h2>Eventos</h2>
            <p>24</p>
        </article>

        <article class="card">
            <h2>Alertas abiertas</h2>
            <p>3</p>
        </article>

        <article class="card">
            <h2>Servidores activos</h2>
            <p>4</p>
        </article>

    </section>

</main>

<?php
require_once 'includes/footer.php';
?>
