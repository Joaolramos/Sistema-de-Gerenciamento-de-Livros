<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>Histórico de Devoluções</title>
    <link rel="stylesheet" href="/static/css/pagina.css">
</head>
<body>
    <h1>Histórico de Livros Devolvidos</h1>
    <table>
        <tr>
            <th>Usuário</th>
            <th>Livro</th>
            <th>Data do Empréstimo</th>
            <th>Data da Devolução</th>
        </tr>
        % for loan in historico:
        <tr>
            <td>{{loan["user_email"]}}</td>
            <td>{{loan["book_id"]}}</td>
            <td>{{loan["loan_date"]}}</td>
            <td>{{loan["return_date"]}}</td>
        </tr>
        % end
    </table>
    <a href="/devolucao">
        <button>Voltar</button>
    </a>
</body>
</html>
