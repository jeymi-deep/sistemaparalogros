<?php
$USUARIO = $USUARIO ?? null;
$publica = $publica ?? false;
?>
</main>
<?php if ($USUARIO && !$publica) { include __DIR__ . '/navbar.php'; } ?>
</div>
<script src="<?= e(url('assets/js/app.js')) ?>" defer></script>
</body>
</html>
