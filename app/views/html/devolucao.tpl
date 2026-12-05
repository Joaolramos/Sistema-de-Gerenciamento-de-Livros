<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Devolver Livro</title>
    <link rel="stylesheet" href="/static/style.css">
</head>
<body>
    <div class="container">
        <h2>Devolver Livro</h2>

        <form id="devolucaoForm">
            <label for="loan_id">ID do Empréstimo:</label>
            <input type="text" id="loan_id" name="loan_id" required>

            <label for="return_date">Data de Devolução (DD-MM-YYYY):</label>
            <input type="date" id="return_date" name="return_date" required>

            <button type="submit">Devolver Livro</button>
        </form>

        <p id="responseMessage"></p>

        <a href="/historico_devolucoes">
            <button>Ver Histórico de Devoluções</button>
        </a>

        <a href="/gerenciamento">Voltar</a>
    </div>

    <script>
        document.getElementById("devolucaoForm").addEventListener("submit", async function(event) {
            event.preventDefault();
            
            const loanId = document.getElementById("loan_id").value;
            const returnDate = document.getElementById("return_date").value;

            const response = await fetch("/devolver_livro", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ loan_id: loanId, return_date: returnDate })
            });

            const result = await response.json();
            const messageElement = document.getElementById("responseMessage");

            if (result.success) {
                messageElement.style.color = "green";
                document.getElementById("loan_id").value = "";
                document.getElementById("return_date").value = "";
                setTimeout(() => location.reload(), 1000);
            } else {
                messageElement.style.color = "red";
            }

            messageElement.textContent = result.message;
        });
    </script>
    
</body>
</html>