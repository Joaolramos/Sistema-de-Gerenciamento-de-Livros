% from datetime import date
% rebase('app/views/html/layout', title='Cadastrar livro', subtitle='Uma nova história para o acervo.', active='livros', auth=False)
<section class="panel">
    <div class="panel-heading">
        <div>
            <h2>Informações do livro</h2>
            <p class="muted">Preencha todos os campos para adicionar um exemplar.</p>
        </div>
        <a class="text-link" href="/ver_livros">Ver acervo</a>
    </div>
    <form id="bookForm" method="post" action="/cadastrar_livro" data-ajax data-next="/ver_livros">
        <div class="form-grid">
            <div class="field full">
                <label for="title">Título</label>
                <input id="title" name="title" type="text" placeholder="Ex.: Dom Casmurro" aria-describedby="book-name-help" required>
                <p class="help" id="book-name-help">Use apenas letras e espaços no título e no nome do autor.</p>
            </div>
            <div class="field">
                <label for="author">Autor</label>
                <input id="author" name="author" type="text" placeholder="Ex.: Machado de Assis" aria-describedby="book-name-help" required>
            </div>
            <div class="field">
                <label for="publisher">Editora</label>
                <input id="publisher" name="publisher" type="text" placeholder="Nome da editora" required>
            </div>
            <div class="field">
                <label for="year">Ano de publicação</label>
                <input id="year" name="year" type="number" min="1" max="{{date.today().year}}" step="1" placeholder="Ex.: 2020" required>
            </div>
            <div class="field">
                <label for="isbn">ISBN</label>
                <input id="isbn" name="isbn" type="text" placeholder="Código de identificação do livro" required>
            </div>
        </div>
        <p class="alert" data-feedback role="status" hidden></p>
        <div class="form-actions">
            <button class="button" type="submit">Cadastrar livro</button>
            <a class="button secondary" href="/ver_livros">Cancelar</a>
        </div>
    </form>
</section>
