# 📱 Post para o LinkedIn (Sem Clichês / Anti-AI Slop)

> **Instruções:** Copie o texto abaixo e cole diretamente no seu perfil do LinkedIn. Se você tirou um print da tela do salão ou do código no VS Code, adicione como imagem no post (posts com imagem têm 3x mais alcance!).

---

Por que ainda ensinamos tecnologia com exemplos desconectados da realidade?

Ao fazer uma atividade recente sobre consultas SQL e Microsoft Copilot no bootcamp da DIO, o desafio sugerido utilizava uma base de dados genérica em inglês sobre Pokémon. 

Para quem está aprendendo a pensar como engenheiro de software, isso cria dois problemas: a barreira da língua e a falta de regras de negócio reais. Na vida prática, nenhum cliente pede um SELECT de pokémons do tipo água. Eles precisam saber ticket médio, comissão e volume de serviços por categoria.

Decidi refatorar o projeto do zero e aplicar a modelagem em um caso de uso real: o salão de beleza e estética da minha família.

O que desenvolvi nesse projeto:

1. **Modelagem de Dados Normalizada (3FN):**
   - Criação de esquema relacional completo (categorias, serviços, clientes, agendamentos e itens).
   - Resolução de regras de negócio complexas: precificação condicional de unhas (alongamento em fibra vs gel, acabamentos simples vs extravagantes) e variações de corte capilar (com e sem escova).

2. **Engenharia de Prompts com Microsoft Copilot:**
   - Em vez de pedir comandos genéricos, apliquei técnicas de *schema grounding* (ancoragem de contexto com o DDL das tabelas).
   - O Copilot gerou consultas analíticas com múltiplos `INNER JOIN`, agrupamentos temporais (`GROUP BY MONTH`) e métricas agregadas sem alucinar colunas.

3. **Interface Web Funcional e de Custo Zero:**
   - Construí uma aplicação responsiva para navegadores (HTML5/CSS3/JS puro).
   - Sem custos de servidor ou mensalidades: o agendamento calcula os valores dinamicamente e encaminha o pedido pronto para o WhatsApp do salão com um clique.

O maior aprendizado aqui foi comprovar que inteligência artificial não substitui a base teórica: para o Copilot gerar o SQL certo, quem está no comando precisa saber exatamente o que esperar da modelagem.

O repositório completo com os scripts SQL, o configurador web e o artigo técnico está disponível no GitHub:
🔗 [Inserir link do seu repositório no GitHub]

#EngenhariaDeSoftware #SQL #BancoDeDados #InteligenciaArtificial #MicrosoftCopilot #DesenvolvimentoWeb #InovacaoPratica #DIO
