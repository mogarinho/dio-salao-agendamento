// Estado da aplicação
    let carrinho = [];

    // Tabela de Preços Dinâmica para Unhas
    const precosUnhas = {
      regiao: {
        manicure: 40,
        pedicure: 40,
        ambos: 75
      },
      tecnica: {
        fibra: 105,
        gel_tips: 90,
        f1: 95,
        banho_gel: 65,
        tradicional: 0
      },
      estilo: {
        simples: 0,
        normais: 15,
        extravagante: 30
      }
    };

    const nomesTecnica = {
      fibra: 'Fibra de Vidro',
      gel_tips: 'Gel na Tips',
      f1: 'Modelo F1',
      banho_gel: 'Banho de Gel',
      tradicional: 'Esmaltação Tradicional'
    };

    const nomesRegiao = {
      manicure: 'Só Manicure',
      pedicure: 'Só Pedicure',
      ambos: 'Manicure + Pedicure'
    };

    const nomesEstilo = {
      simples: 'Simples',
      normais: 'Normais (Francesinha/Glitter)',
      extravagante: 'Extravagantes (Pedrarias/3D)'
    };

    // Navegação por Abas
    function switchTab(tabName) {
      document.querySelectorAll('.tab-btn').forEach(btn => btn.classList.remove('active'));
      document.querySelectorAll('.catalog-section').forEach(sec => sec.classList.remove('active'));
      
      const targetBtn = Array.from(document.querySelectorAll('.tab-btn')).find(b => b.textContent.toLowerCase().includes(tabName));
      if (targetBtn) targetBtn.classList.add('active');

      const targetSec = document.getElementById('tab-' + tabName);
      if (targetSec) targetSec.classList.add('active');
    }

    // Atualização de Preço Dinâmico do Card de Unhas
    function getUnhasConfig() {
      const regiao = document.querySelector('input[name="unha_regiao"]:checked').value;
      const tecnica = document.querySelector('input[name="unha_tecnica"]:checked').value;
      const estilo = document.querySelector('input[name="unha_estilo"]:checked').value;

      let total = precosUnhas.regiao[regiao] + precosUnhas.tecnica[tecnica] + precosUnhas.estilo[estilo];

      return {
        regiao,
        tecnica,
        estilo,
        preco: total,
        titulo: `${nomesRegiao[regiao]} - ${nomesTecnica[tecnica]} (${nomesEstilo[estilo]})`
      };
    }

    function atualizarPrecoUnhas() {
      const config = getUnhasConfig();
      document.getElementById('unha_preview_nome').innerText = config.titulo;
      document.getElementById('unha_preview_preco').innerText = formatarDinheiro(config.preco);
    }

    function formatarDinheiro(valor) {
      return valor.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
    }

    // Adicionar item de Unha configurado
    function adicionarUnhaCustomizada() {
      const config = getUnhasConfig();
      carrinho.push({
        id: Date.now(),
        nome: config.titulo,
        categoria: 'Unhas Customizadas',
        preco: config.preco
      });
      renderizarCarrinho();
    }

    // Adicionar serviço pré-definido
    function adicionarServico(nome, preco, categoria) {
      carrinho.push({
        id: Date.now() + Math.random(),
        nome: nome,
        categoria: categoria,
        preco: preco
      });
      renderizarCarrinho();
    }

    function removerServico(id) {
      carrinho = carrinho.filter(item => item.id !== id);
      renderizarCarrinho();
    }

    function renderizarCarrinho() {
      const container = document.getElementById('cart-list');
      const countEl = document.getElementById('cart-count');
      const totalEl = document.getElementById('cart-total-value');

      countEl.innerText = `${carrinho.length} item${carrinho.length === 1 ? '' : 's'}`;

      if (carrinho.length === 0) {
        container.innerHTML = `
          <div class="empty-cart-msg">
            <i class="fa-regular fa-calendar-plus" style="font-size: 2.2rem; color: #cfc5c0; margin-bottom: 8px; display: block;"></i>
            Nenhum serviço selecionado ainda.<br>Clique em <strong>+ Adicionar</strong> ao lado de qualquer procedimento!
          </div>
        `;
        totalEl.innerText = formatarDinheiro(0);
        return;
      }

      let total = 0;
      let html = '';

      carrinho.forEach(item => {
        total += item.preco;
        html += `
          <div class="cart-item">
            <div>
              <div class="cart-item-title">${item.nome}</div>
              <div class="cart-item-sub">${item.categoria} • ${formatarDinheiro(item.preco)}</div>
            </div>
            <button class="btn-remove" onclick="removerServico(${item.id})" title="Remover"><i class="fa-solid fa-trash-can"></i></button>
          </div>
        `;
      });

      container.innerHTML = html;
      totalEl.innerText = formatarDinheiro(total);
    }

    // Finalizar Agendamento
    function finalizarAgendamento(e) {
      e.preventDefault();
      if (carrinho.length === 0) {
        alert('Por favor, selecione pelo menos um serviço antes de confirmar!');
        return;
      }

      const nome = document.getElementById('cliente_nome').value;
      const whats = document.getElementById('cliente_whats').value;
      const data = document.getElementById('agend_data').value;
      const hora = document.getElementById('agend_hora').value;
      const obs = document.getElementById('agend_obs').value;

      const [ano, mes, dia] = data.split('-');
      const dataFormatada = `${dia}/${mes}/${ano}`;

      let total = carrinho.reduce((acc, curr) => acc + curr.preco, 0);

      // Montar comprovante visual
      const listaServicos = carrinho.map(c => `• ${c.nome} (${formatarDinheiro(c.preco)})`).join('<br>');
      document.getElementById('comprovante-detalhes').innerHTML = `
        <strong>Cliente:</strong> ${nome}<br>
        <strong>Telefone:</strong> ${whats}<br>
        <strong>Data e Hora:</strong> ${dataFormatada} às ${hora}<br>
        <hr style="margin: 8px 0; border: none; border-top: 1px dashed var(--border-color);">
        <strong>Serviços:</strong><br>
        <div style="margin: 4px 0 8px 6px;">${listaServicos}</div>
        <hr style="margin: 8px 0; border: none; border-top: 1px dashed var(--border-color);">
        <strong>Total a Pagar:</strong> <span style="font-weight:700; color:var(--primary-dark);">${formatarDinheiro(total)}</span>
        ${obs ? `<br><small><strong>Obs:</strong> ${obs}</small>` : ''}
      `;

      // Montar link direto de WhatsApp
      const textoZap = encodeURIComponent(
        `Olá Studio Bella Arte! Gostaria de confirmar meu agendamento:\n\n` +
        `👤 *Cliente:* ${nome}\n` +
        `📅 *Data:* ${dataFormatada} às ${hora}\n` +
        `💅 *Serviços:*\n${carrinho.map(c => `- ${c.nome} (${formatarDinheiro(c.preco)})`).join('\n')}\n\n` +
        `💰 *Valor Total:* ${formatarDinheiro(total)}\n` +
        (obs ? `📝 *Observação:* ${obs}\n` : '') +
        `Aguardo confirmação!`
      );
      
      const numeroLimpo = whats.replace(/\D/g, '');
      document.getElementById('btn-enviar-whats').onclick = () => {
        window.open(`https://api.whatsapp.com/send?text=${textoZap}`, '_blank');
      };

      document.getElementById('modal-sucesso').classList.add('active');
    }

    function fecharModalSucesso() {
      document.getElementById('modal-sucesso').classList.remove('active');
      carrinho = [];
      renderizarCarrinho();
      document.getElementById('form-agendamento').reset();
      setDefaultDate();
    }

    // Modal SQL
    function openSqlModal() {
      document.getElementById('modal-sql').classList.add('active');
    }

    function fecharSqlModal() {
      document.getElementById('modal-sql').classList.remove('active');
    }

    function copiarSql() {
      const textarea = document.getElementById('sql-text');
      textarea.select();
      document.execCommand('copy');
      alert('Código SQL copiado para a área de transferência com sucesso!');
    }

    // Data mínima de hoje para o input
    function setDefaultDate() {
      const hoje = new Date();
      const ano = hoje.getFullYear();
      const mes = String(hoje.getMonth() + 1).padStart(2, '0');
      const dia = String(hoje.getDate()).padStart(2, '0');
      const dataInput = document.getElementById('agend_data');
      dataInput.min = `${ano}-${mes}-${dia}`;
      dataInput.value = `${ano}-${mes}-${dia}`;
    }

    window.onload = function() {
      atualizarPrecoUnhas();
      setDefaultDate();
    };
