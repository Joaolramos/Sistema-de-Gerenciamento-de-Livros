// Interações compartilhadas: formulários, seleção inicial e busca nas listagens.
document.addEventListener('DOMContentLoaded', () => {
    const query = new URLSearchParams(window.location.search);
    ['book_id', 'loan_id'].forEach(name => {
        const field = document.querySelector(`select[name="${name}"]`);
        if (field && [...field.options].some(option => option.value === query.get(name))) {
            field.value = query.get(name);
        }
    });

    document.querySelectorAll('form[data-ajax]').forEach(form => {
        form.addEventListener('submit', async event => {
            event.preventDefault();
            if (form.dataset.confirm && !window.confirm(form.dataset.confirm)) return;
            const feedback = form.querySelector('[data-feedback]');
            const button = form.querySelector('[type="submit"]');
            const originalText = button.textContent;
            const show = (message, success = false) => {
                feedback.textContent = message;
                feedback.classList.toggle('success', success);
                feedback.hidden = false;
            };
            feedback.hidden = true;
            const data = new FormData(form);
            if (data.get('confirm_password') !== null && data.get('password') !== data.get('confirm_password')) {
                show('As senhas não coincidem. Confira os dois campos.');
                return;
            }
            button.disabled = true;
            button.textContent = 'Aguarde…';
            try {
                const jsonBody = form.hasAttribute('data-json');
                const response = await fetch(form.action, {
                    method: form.method || 'POST',
                    credentials: 'same-origin',
                    headers: jsonBody ? {'Content-Type': 'application/json'} : {},
                    body: jsonBody ? JSON.stringify(Object.fromEntries(data)) : data
                });
                const result = await response.json();
                if (!response.ok || !result.success) {
                    show(result.message || 'Não foi possível concluir. Confira os dados e tente novamente.');
                    return;
                }
                // Evita um retorno silencioso ao login quando o cookie não é enviado.
                if (form.getAttribute('action') === '/portal') {
                    const session = await fetch('/get_username', {credentials: 'same-origin'});
                    if (!(await session.json()).success) {
                        show('O navegador não manteve sua sessão. Abra o sistema em http://127.0.0.1:8080 e tente novamente.');
                        return;
                    }
                }
                show(result.message || 'Tudo certo! Abrindo a próxima página…', true);
                const next = form.dataset.next || result.redirect;
                if (next) window.location.assign(next);
            } catch (error) {
                show('Não foi possível conectar ao sistema. Confira se o servidor está ligado e tente novamente.');
            } finally {
                button.disabled = false;
                button.textContent = originalText;
            }
        });
    });

    const normalize = text => text.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLocaleLowerCase('pt-BR');
    document.querySelectorAll('[data-filter]').forEach(input => {
        input.addEventListener('input', () => {
            const body = document.getElementById(input.dataset.filter);
            if (!body) return;
            const term = normalize(input.value.trim());
            let count = 0;
            body.querySelectorAll('[data-search]').forEach(row => {
                row.hidden = !normalize(row.dataset.search).includes(term);
                if (!row.hidden) count++;
            });
            document.querySelectorAll('[data-filter-empty]').forEach(empty => {
                if (empty.dataset.filterEmpty === input.dataset.filter) empty.hidden = count > 0;
            });
        });
    });
});
