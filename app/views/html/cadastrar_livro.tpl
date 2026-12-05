<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cadastrar Livro</title>
    <script>
        function submitBookForm(event) {
            event.preventDefault(); // Impede o envio tradicional do formulário
            
            const formData = new FormData(document.getElementById('bookForm'));

            fetch('/cadastrar_livro', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Livro cadastrado com sucesso!');
                    window.location.href = '/gerenciamento'; // Redireciona após sucesso
                } else {
                    alert('Erro ao cadastrar livro: ' + data.message);
                }
            })
            .catch(error => {
                alert('Erro ao cadastrar livro!');
                console.error('Erro:', error);
            });
        }
    </script>
</head>
<body>
    <h1>Cadastrar Livro</h1>

    <form id="bookForm" onsubmit="submitBookForm(event)">
        <label for="title">Título:</label>
        <input type="text" name="title" required><br>

        <label for="author">Autor:</label>
        <input type="text" name="author" required><br>

        <label for="publisher">Editora:</label>
        <input type="text" name="publisher" required><br>

        <label for="year">Ano:</label>
        <input type="number" name="year" required><br>

        <label for="isbn">ISBN:</label>
        <input type="text" name="isbn" required><br>

        <button type="submit">Cadastrar Livro</button>
    </form>

    <!-- Botão de voltar -->
    <button onclick="window.location.href='/gerenciamento'">Voltar</button>
</body>
</html>
