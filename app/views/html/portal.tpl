<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Portal de Login</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='css/portal.css') }}">
</head>
<body>
    <h1>Sistema de Biblioteca Virtual</h1>
    <p><em>Um livro é uma porta para mil mundos, basta abrir e viajar.</em></p>

    <h2>Login</h2>
    <form id="loginForm" method="POST" action="/portal">
        <label for="email">E-mail:</label>
        <input id="email" name="email" type="email" required /><br>

        <label for="password">Senha:</label>
        <input id="password" name="password" type="password" required /><br>

        <input value="Login" type="submit" />
    </form>

    <!-- Botão para cadastro -->
    <p>Não tem conta? <a href="/register"><button>Cadastre-se</button></a></p>

    <script>
        // Adiciona um listener para o formulário de login
        document.getElementById("loginForm").addEventListener("submit", function(event) {
            event.preventDefault(); // Evita o envio tradicional do formulário

            let formData = new FormData(this);

            fetch("/portal", {
                method: "POST",
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    window.location.href = data.redirect; // Redireciona para a página de gerenciamento
                } else {
                    alert(data.message); // Exibe erro
                }
            })
            .catch(error => {
                console.error(error);
                alert("Ocorreu um erro ao processar o login. Tente novamente.");
            });
        });
    </script>
</body>
</html>