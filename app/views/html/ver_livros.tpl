<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lista de Livros</title>
</head>
<body>
    <h1>Lista de Livros</h1>
    <ul>
        % for book in books:
            <li><strong>{{book['title']}}</strong> - {{book['author']}} ({{book['year']}})</li>
        % end
    </ul>
    <!-- Botão de voltar -->
    <button onclick="window.location.href='/gerenciamento'">Voltar</button>
</body>

</html>