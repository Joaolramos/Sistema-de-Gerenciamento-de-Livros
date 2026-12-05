% rebase('app/views/html/layout', title='Leitores da biblioteca', subtitle='Conheça as pessoas que fazem parte desta biblioteca.', active='usuarios')
<section class="panel" aria-labelledby="leitores-heading">
    <div class="panel-heading">
        <div>
            <h2 id="leitores-heading">Leitores cadastrados <span class="badge muted">{{len(usuarios)}}</span></h2>
            <p class="help">Use o e-mail do leitor para identificar seus empréstimos.</p>
        </div>
    </div>
    % if usuarios:
    <div class="toolbar">
        <label class="field" for="buscar-leitores">
            <span>Buscar leitor</span>
            <input class="search-input" id="buscar-leitores" type="search" placeholder="Nome ou e-mail…" data-filter="leitores-lista" aria-label="Buscar leitores por nome ou e-mail">
        </label>
    </div>
    <div class="table-wrap" tabindex="0" role="region" aria-label="Leitores cadastrados">
        <table class="data-table">
            <thead><tr><th scope="col">Nome</th><th scope="col">E-mail</th></tr></thead>
            <tbody id="leitores-lista">
                % for usuario in usuarios:
                <tr data-search="{{usuario.get('username', '')}} {{usuario.get('email', '')}}">
                    <td data-label="Nome"><span class="row-title">{{usuario.get('username') or 'Nome não informado'}}</span></td>
                    <td data-label="E-mail">{{usuario.get('email') or 'E-mail não informado'}}</td>
                </tr>
                % end
            </tbody>
        </table>
    </div>
    <p class="empty-state" data-filter-empty="leitores-lista" role="status" hidden>Nenhum leitor encontrado. Confira o nome ou e-mail da busca.</p>
    % else:
    <div class="empty-state">
        <h3>A biblioteca está esperando seus leitores</h3>
        <p>As pessoas que criarem uma conta aparecerão aqui.</p>
    </div>
    % end
</section>
