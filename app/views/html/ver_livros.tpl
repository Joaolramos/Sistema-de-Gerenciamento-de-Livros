% rebase('app/views/html/layout', title='Acervo de livros', subtitle='Encontre sua próxima leitura e acompanhe a disponibilidade do acervo.', active='livros')
<section class="panel" aria-labelledby="acervo-heading">
    <div class="panel-heading">
        <div>
            <h2 id="acervo-heading">Todos os livros <span class="badge muted">{{len(books)}}</span></h2>
            <p class="help">Uma biblioteca de possibilidades, organizada em um só lugar.</p>
        </div>
        <a class="button" href="/cadastrar_livro">Cadastrar livro <span aria-hidden="true">+</span></a>
    </div>
    % if books:
    <div class="toolbar">
        <label class="field" for="buscar-livros">
            <span>Buscar no acervo</span>
            <input class="search-input" id="buscar-livros" type="search" placeholder="Título, autor, editora ou ISBN…" data-filter="livros-lista" aria-label="Buscar livros por título, autor, editora ou ISBN">
        </label>
        <span class="help">{{len(books) - sum(1 for book in books if book['id'] in loaned_ids)}} disponíveis para empréstimo</span>
    </div>
    <div class="table-wrap" tabindex="0" role="region" aria-label="Acervo de livros">
        <table class="data-table">
            <thead>
                <tr>
                    <th scope="col">Livro</th>
                    <th scope="col">Publicação</th>
                    <th scope="col">ISBN</th>
                    <th scope="col">Disponibilidade</th>
                    <th scope="col">Ação</th>
                </tr>
            </thead>
            <tbody id="livros-lista">
                % for book in books:
                <tr data-search="{{' '.join(str(book.get(key, '')) for key in ('title', 'author', 'publisher', 'year', 'isbn'))}}">
                    <td data-label="Livro"><span class="row-title">{{book['title']}}</span><span class="help">{{book['author']}}</span></td>
                    <td data-label="Publicação"><span class="row-title">{{book.get('publisher') or 'Editora não informada'}}</span><span class="help">{{book.get('year') or 'Ano não informado'}}</span></td>
                    <td data-label="ISBN">{{book.get('isbn') or 'Não informado'}}</td>
                    % if book['id'] in loaned_ids:
                    <td data-label="Disponibilidade"><span class="badge warning">Emprestado</span></td>
                    <td data-label="Ação"><a class="text-link" href="/ver_emprestimos">Ver empréstimos</a></td>
                    % else:
                    <td data-label="Disponibilidade"><span class="badge success">Disponível</span></td>
                    <td data-label="Ação"><a class="text-link" href="/emprestar_livro?book_id={{book['id']}}" aria-label="Emprestar {{book['title']}}">Emprestar</a></td>
                    % end
                </tr>
                % end
            </tbody>
        </table>
    </div>
    <p class="empty-state" data-filter-empty="livros-lista" role="status" hidden>Nenhum livro encontrado. Tente outro título, autor ou ISBN.</p>
    % else:
    <div class="empty-state">
        <h3>Seu acervo começa aqui</h3>
        <p>Cadastre o primeiro livro para organizar a biblioteca e começar os empréstimos.</p>
        <a class="button secondary" href="/cadastrar_livro">Adicionar primeiro livro</a>
    </div>
    % end
</section>
