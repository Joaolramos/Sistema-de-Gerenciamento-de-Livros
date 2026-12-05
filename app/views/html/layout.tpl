% auth = get('auth', False)
% active = get('active', '')
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#173f35">
    <title>{{title}} · Estante</title>
    <link rel="icon" href="/static/img/estante.svg" type="image/svg+xml">
    <link rel="stylesheet" href="/static/css/app.css">
    <script src="/static/js/app.js" defer></script>
</head>
<body class="{{'auth-page' if auth else 'app-page'}}">
<a class="skip-link" href="#conteudo">Ir para o conteúdo</a>
% if auth:
<main id="conteudo" class="auth-main">{{!base}}</main>
% else:
<aside class="sidebar">
    <a class="brand" href="/gerenciamento"><img src="/static/img/estante.svg" width="38" height="38" alt=""><span>Estante<small>SUA BIBLIOTECA DIGITAL</small></span></a>
    <span class="nav-caption">BIBLIOTECA</span>
    <nav aria-label="Navegação principal">
    % for key, href, label, icon in [('painel', '/gerenciamento', 'Visão geral', 'grid'), ('livros', '/ver_livros', 'Acervo de livros', 'book'), ('usuarios', '/ver_usuarios', 'Leitores', 'users'), ('emprestimos', '/ver_emprestimos', 'Empréstimos', 'swap'), ('devolucoes', '/historico_devolucoes', 'Devoluções', 'history')]:
        <a href="{{href}}" class="nav-link {{'active' if active == key else ''}}" {{! 'aria-current="page"' if active == key else ''}}><svg aria-hidden="true"><use href="/static/img/icons.svg#{{icon}}"></use></svg>{{label}}</a>
    % end
    </nav>
    <div class="sidebar-bottom">
        <div class="sidebar-note"><span class="eyebrow">UM LIVRO, MUITAS IDEIAS</span><p>Conhecimento fica melhor quando é compartilhado.</p></div>
        <a href="/perfil" class="nav-link {{'active' if active == 'perfil' else ''}}"><svg aria-hidden="true"><use href="/static/img/icons.svg#user"></use></svg>Meu perfil</a>
        <form action="/logout" method="post"><button class="nav-link logout" type="submit"><svg aria-hidden="true"><use href="/static/img/icons.svg#exit"></use></svg>Sair</button></form>
    </div>
</aside>
<div class="workspace">
    <header class="topbar"><span>Biblioteca <span class="breadcrumb-separator">/</span> <strong>{{title}}</strong></span><span class="topbar-label">Projeto acadêmico</span></header>
    <main id="conteudo" class="main-content">
        <header class="page-intro"><div><span class="eyebrow">SUA BIBLIOTECA, EM DIA</span><h1>{{title}}</h1><p>{{get('subtitle', '')}}</p></div></header>
        {{!base}}
    </main>
    <footer class="site-footer">Estante <span>Organize livros. Compartilhe histórias.</span></footer>
</div>
% end
</body>
</html>
