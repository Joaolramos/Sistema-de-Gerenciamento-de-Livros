<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Realizar Empréstimo</title>
    <script>
        function submitLoanForm(event) {
            event.preventDefault(); // Impede o envio padrão do formulário
            
            const email = document.getElementById('user_email').value;
            const bookId = document.getElementById('book_id').value;

            fetch('/emprestar_livro', {  // Corrigida a rota aqui!
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({ email: email, book_id: bookId })
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Empréstimo registrado com sucesso!');
                } else {
                    alert('Erro ao registrar empréstimo: ' + data.message);
                }
            })
            .catch(err => alert('Erro: ' + err));
        }
    </script>
</head>
<body>
    <h1>Emprestar Livro</h1>
    <form onsubmit="submitLoanForm(event)">
        <label for="user_email">E-mail do Usuário:</label>
        <input type="email" id="user_email" name="email" required>

        <label for="book_id">ID do Livro:</label>
        <input type="text" id="book_id" name="book_id" required>

        <button type="submit">Emprestar Livro</button>
    </form>

    <!-- Botão de voltar -->
    <button onclick="window.location.href='/gerenciamento'">Voltar</button>
</body>
</html>
