# 💅 Studio Bella Arte - Sistema de Agendamento & Modelagem SQL

![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo-success?style=for-the-badge)
![SQL](https://img.shields.io/badge/SQL-ANSI%20%2F%20MySQL%20%2F%20SQLite-blue?style=for-the-badge&logo=mysql)
![Copilot](https://img.shields.io/badge/AI-Microsoft%20Copilot-8A2BE2?style=for-the-badge&logo=microsoft)
![Frontend](https://img.shields.io/badge/Frontend-HTML5%20%2F%20CSS3%20%2F%20Vanilla%20JS-E34F26?style=for-the-badge&logo=html5)

Solução ponta a ponta desenvolvida no bootcamp **Bradesco - Agentes de IA do Zero à Prática (DIO)**, aplicando modelagem relacional avançada de banco de dados e engenharia de prompts assistida por **Microsoft Copilot** a um problema de negócio real: o fluxo de precificação e agendamentos de um salão de estética e beleza.

---

### 🗄️ Destaque Técnico: Modelagem e Consultas SQL
Este projeto tem como núcleo a **modelagem relacional e análise de dados em SQL** para o fluxo de um salão de estética e beleza, com:
- **DDL e carga de dados** em `banco_salao.sql` (`CATEGORIAS`, `SERVICOS`, `ITENS_AGENDAMENTO`, `AGENDAMENTOS` e `CLIENTES`)
- **Consultas analíticas e operacionais** em `minhas_consultas.sql` e apoio de prompts em `consultas_copilot.md`
- **Interface web de apoio** em `index.html` (apenas camada visual/simulação de agendamento, sem backend próprio)

## 🎯 Por que este projeto existe?

A maioria dos cursos de tecnologia ensina SQL utilizando bases sintéticas e lúdicas (como Pokémons ou inventários fictícios em inglês). Este projeto nasceu da necessidade de:
1. Trabalhar com um **caso de uso do mundo real** com regras de negócio autênticas e complexas.
2. Eliminar barreiras linguísticas e conceituais, focando em **engenharia relacional sólida**.
3. Gerar **impacto prático imediato** para um microempreendimento familiar (sem custos com mensalidades de software ou servidores caros).

---

## 🏗️ Arquitetura do Sistema

```mermaid
erDiagram
    CATEGORIAS ||--o{ SERVICOS : "possui"
    SERVICOS ||--o{ ITENS_AGENDAMENTO : "compoe"
    AGENDAMENTOS ||--|{ ITENS_AGENDAMENTO : "contem"
    CLIENTES ||--o{ AGENDAMENTOS : "realiza"

    CATEGORIAS {
        int id_categoria PK
        string nome
        string descricao
    }
    SERVICOS {
        int id_servico PK
        int id_categoria FK
        string subcategoria
        string nome_servico
        string tipo_variacao
        string nivel_acabamento
        decimal preco
        int tempo_estimado_min
    }
    CLIENTES {
        int id_cliente PK
        string nome
        string telefone
        datetime data_cadastro
    }
    AGENDAMENTOS {
        int id_agendamento PK
        int id_cliente FK
        date data_agendamento
        time horario_agendamento
        string status
        decimal valor_total
    }
    ITENS_AGENDAMENTO {
        int id_item PK
        int id_agendamento FK
        int id_servico FK
        decimal preco_cobrado
    }
```

---

## 💅 Árvore de Serviços e Regras de Negócio Modeladas

* **Unhas:**
  * Divisão por região: *Só Manicure*, *Só Pedicure* ou *Combo Ambos*.
  * Técnicas de alongamento: *Fibra de Vidro*, *Gel na Tips*, *Modelo F1 (Dual Form)*, *Banho de Gel* ou *Tradicional*.
  * Acabamento: *Simples* (liso), *Normais* (francesinha/glitter), *Extravagantes* (pedrarias/3D).
* **Cabelo:**
  * **Tintura:** Divisão em *Com Descoloração* (Mechas, Retoque de Raiz, Global, Pontas/Californianas) e *Sem Descoloração* (Coloração Global, Retoque).
  * **Corte:** Opções *Lavar + Cortar (sem escova)*, *Lavar + Cortar + Escovar* e *Lavar + Escovar*.
  * **Procedimentos:** *Progressiva Orgânica*, *Botox Anti-Frizz*, *Cronograma Capilar*.
* **Rosto:**
  * Design de Sobrancelhas, Extensão de Cílios, Limpeza de Pele Profunda.
  * **Micropigmentação especializada:** Divisão entre *Labial* (Aquarelle Lips) e *Sobrancelhas* (Fio a Fio/Shadow Line).
* **Spa & Bem-Estar:**
  * Massagem Relaxante com óleos essenciais, Drenagem Linfática, Banho de Lua e Circuito Spa Day Completo.

---

## 🤖 Engenharia de Prompts com Microsoft Copilot

Para evitar alucinações de esquema (onde a IA inventa colunas inexistentes), este projeto implementa a técnica de **Schema Grounding**: o DDL contido em [`banco_salao.sql`](banco_salao.sql) é utilizado como âncora de contexto no editor para que o Copilot gere comandos SQL precisos.

Exemplo de consulta analítica gerada pelo Copilot:
```sql
-- Faturamento e volume de clientes por categoria no mês atual
SELECT 
    c.nome AS categoria,
    COUNT(DISTINCT a.id_cliente) AS total_clientes,
    SUM(ia.preco_cobrado) AS faturamento_total
FROM categorias c
INNER JOIN servicos s ON c.id_categoria = s.id_categoria
INNER JOIN itens_agendamento ia ON s.id_servico = ia.id_servico
INNER JOIN agendamentos a ON ia.id_agendamento = a.id_agendamento
WHERE MONTH(a.data_agendamento) = MONTH(CURRENT_DATE())
GROUP BY c.id_categoria, c.nome
ORDER BY faturamento_total DESC;
```

---

## 🌐 Como Executar o Projeto

### 1. Interface Web (Agendamento Online)
Não requer instalação de Node.js, PHP ou banco de dados local.
1. Abra a pasta do projeto.
2. Dê um duplo clique no arquivo [`index.html`](index.html).
3. O sistema abrirá em qualquer navegador moderno com configurador dinâmico de preços e envio direto para o WhatsApp.

### 2. Banco de Dados SQL
* Execute o script [`banco_salao.sql`](banco_salao.sql) em qualquer SGBD compatível com ANSI SQL (MySQL, PostgreSQL, MariaDB ou SQLite via extensão do VS Code).
* As *seeds* contêm dados realistas já populados para testes imediatos.

---

## 📚 Documentos Inclusos

* 📄 [`ARTIGO_DIO_CIENTIFICO.md`](ARTIGO_DIO_CIENTIFICO.md): Artigo técnico formatado em padrão acadêmico sobre a substituição de bases didáticas genéricas por problemas reais.
* 📱 [`POST_LINKEDIN.md`](POST_LINKEDIN.md): Texto de divulgação profissional para redes sociais, redigido sob a ótica *No-AI-Slop*.
* 💡 [`consultas_copilot.md`](consultas_copilot.md): Guia de prompts comentados para treinamento e testes com LLMs.

---

Desenvolvido por **mieno** no bootcamp **Bradesco - Agentes de IA do Zero à Prática** (Digital Innovation One).
