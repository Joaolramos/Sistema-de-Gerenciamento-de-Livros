<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cadastro</title>
    <script>
        function register(event) {
            event.preventDefault(); // Evita o reload da página
            
            let formData = new FormData(document.getElementById("registerForm"));

            fetch("/register", {
                method: "POST",
                body: formData
            })
            .then(response => {
                if (response.ok) {
                    return response.json(); // Processa a resposta JSON
                } else {
                    throw new Error("Erro na requisição: " + response.statusText);
                }
            })
            .then(data => {
                if (data.success) {
                    alert("Usuário cadastrado com sucesso!"); // Exibe mensagem de sucesso
                    window.location.href = data.redirect; // Redireciona para a página de login
                } else {
                    alert(data.message); // Exibe erro
                }
            })
            .catch(error => {
                console.error(error);
                alert("Ocorreu um erro ao processar o cadastro. Tente novamente.");
            });
        }
    </script>
</head>
<body>

    <h1>Cadastro</h1>

    <form id="registerForm" onsubmit="register(event)">
        <label for="username">Nome:</label>
        <input id="username" name="username" type="text" required /><br>

        <label for="email">E-mail:</label>
        <input id="email" name="email" type="email" required /><br>

        <label for="password">Senha:</label>
        <input id="password" name="password" type="password" required /><br>

        <label for="confirm_password">Confirme a Senha:</label>
        <input id="confirm_password" name="confirm_password" type="password" required /><br>

        <input value="Cadastrar" type="submit" />
    </form>

    <p>Já tem uma conta? <a href="/portal">Faça login aqui</a></p>

</body>
</html>