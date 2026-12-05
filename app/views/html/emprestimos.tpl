<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Empréstimos</title>
    <link rel="stylesheet" href="/static/css/pagina.css">
</head>
<body>
    <h1>Livros Emprestados</h1>
    <table border="1">
        <thead>
            <tr>
                <th>ID Empréstimo</th>
                <th>Email do Usuário</th>
                <th>ID do Livro</th>
                <th>Data do Empréstimo</th>
                <th>Data de Devolução</th>
            </tr>
        </thead>
        <tbody>
            % for emprestimo in emprestimos:
            <tr>
                <td>{{ emprestimo['loan_id'] }}</td>
                <td>{{ emprestimo['user_email'] or 'Não disponível' }}</td>
                <td>{{ emprestimo['book_id'] }}</td>
                <td>{{ emprestimo['loan_date'] }}</td>
                <td>{{ emprestimo.get('return_date', 'Não disponível') }}</td>
            </tr>
            % end
        </tbody>
    </table>
    <!-- Botão de voltar -->
    <button onclick="window.location.href='/gerenciamento'">Voltar</button>
</body>
</html>
