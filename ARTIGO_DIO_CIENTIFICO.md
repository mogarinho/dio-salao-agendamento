# SQL e Copilot na Prática: Modelando um Salão de Beleza Real

**Autor:** Desenvolvedor / Estudante de Tecnologia  
**Contexto:** Bootcamp Bradesco - Agentes de IA do Zero à Prática (DIO)  
**Projeto de Referência:** Sistema de Agendamento e Gestão de Serviços para Salão de Beleza  
**Repositório:** [dio-agent-main](https://github.com)  

---

## Resumo (Abstract)

Este trabalho apresenta o desenvolvimento de um ecossistema completo de modelagem de dados relacional (SQL) assistido por Modelos de Linguagem de Grande Escala (LLMs), especificamente o Microsoft Copilot, aplicado a um caso de uso real do setor de estética e beleza. Frequentemente, materiais didáticos utilizam bases de dados lúdicas e descontextualizadas (como catálogos de jogos ou dados sintéticos simplórios), o que gera um abismo entre o aprendizado teórico e os desafios práticos de engenharia de software (como cardinalidade N:M, variação de preços por técnica e regras de negócio complexas). Este artigo documenta a substituição desse paradigma por uma modelagem normalizada (até a 3ª Forma Normal), a metodologia de ancoragem de prompts (*schema grounding*) para geração precisa de consultas SQL sem alucinações e a implementação de uma camada de interface *client-side* funcional, sem custos de infraestrutura, pronta para adoção imediata por microempreendedores.

**Palavras-chave:** Banco de Dados Relacional, SQL, Microsoft Copilot, Engenharia de Prompts, Modelagem de Dados, Pequenas Empresas.

---

## 1. Introdução e Contextualização do Problema

O aprendizado de SQL (*Structured Query Language*) é um dos pilares da ciência de dados e da engenharia de software. Tradicionalmente, cursos e tutoriais introduzem a sintaxe por meio de conjuntos de dados clássicos — frequentemente em inglês e baseados em universos lúdicos (como bases de dados de Pokémon, heróis ou inventários hipotéticos).

Embora úteis para ilustrar operadores primitivos (`SELECT`, `WHERE`), tais modelos falham em três aspectos fundamentais:

1. **Desconexão Cognitiva:** Alunos sem familiaridade com a cultura pop de referência ou com a língua inglesa enfrentam uma barreira adicional de compreensão que nada tem a ver com a lógica relacional.
2. **Subdimensionamento de Regras de Negócio:** Tabelas lúdicas raramente exigem modelar regras do mundo real, como variação condicional de preço (ex.: corte de cabelo com ou sem escovação) ou composição de serviços dependentes (ex.: manicure tradicional versus alongamento em fibra de vidro com acabamentos distintos).
3. **Falta de Utilidade Imediata:** O código produzido não gera valor prático para a comunidade ou para a economia local do estudante.

Diante disso, o objetivo deste trabalho foi reformular o desafio prático do curso da DIO, substituindo o tema padrão por um caso de negócio autêntico: o fluxo de precificação, agendamento e análise de métricas de um salão de beleza e estética feminino.

---

## 2. Modelagem Relacional e Normalização

Para atender à complexidade do negócio sem redundância de dados, a estrutura relacional foi dividida em cinco entidades principais:

```
[categorias] (1) <--- (N) [servicos] (1) <--- (N) [itens_agendamento]
                                                        |
                                                       (N)
                                                        |
[clientes]   (1) <--------------------------- (N) [agendamentos]
```

### 2.1. Normalização até a 3ª Forma Normal (3FN)

* **1FN (Primeira Forma Normal):** Atributos atômicos. Em vez de armazenar opções de acabamento como listas de texto em uma única coluna, cada variação de serviço (`tipo_variacao`, `nivel_acabamento`) compõe uma tupla distinta na tabela `servicos`.
* **2FN (Segunda Forma Normal):** Todos os atributos não-chave dependem integralmente da chave primária. Na tabela associativa `itens_agendamento`, a chave primária artificial (`id_item`) garante que os preços registrados correspondam estritamente ao momento histórico da transação (`preco_cobrado`), isolando alterações futuras de tabela de preços.
* **3FN (Terceira Forma Normal):** Inexistência de dependências transitivas. A descrição e nome da categoria residem exclusivamente em `categorias`, sendo referenciados em `servicos` via chave estrangeira (`id_categoria`).

### 2.2. O DDL Implementado (Definição de Esquema)

```sql
CREATE TABLE categorias (
    id_categoria INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    descricao VARCHAR(255)
);

CREATE TABLE servicos (
    id_servico INT PRIMARY KEY AUTO_INCREMENT,
    id_categoria INT NOT NULL,
    subcategoria VARCHAR(50) NOT NULL,
    nome_servico VARCHAR(100) NOT NULL,
    tipo_variacao VARCHAR(100),
    nivel_acabamento VARCHAR(50),
    preco DECIMAL(10, 2) NOT NULL,
    tempo_estimado_min INT NOT NULL,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE agendamentos (
    id_agendamento INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT NOT NULL,
    data_agendamento DATE NOT NULL,
    horario_agendamento TIME NOT NULL,
    status VARCHAR(30) DEFAULT 'Confirmado',
    observacoes TEXT,
    valor_total DECIMAL(10, 2) NOT NULL,
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE itens_agendamento (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    id_agendamento INT NOT NULL,
    id_servico INT NOT NULL,
    preco_cobrado DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_agendamento) REFERENCES agendamentos(id_agendamento),
    FOREIGN KEY (id_servico) REFERENCES servicos(id_servico)
);
```

---

## 3. Engenharia de Prompts e Assistência por IA (Microsoft Copilot)

Ao utilizar ferramentas generativas como o Microsoft Copilot para escrever consultas SQL, o maior risco técnico é a **alucinação de schema** — isto é, o modelo inventar tabelas ou nomes de colunas que não existem no banco.

### 3.1. Estratégia de Ancoragem (Schema Grounding)

Para eliminar esse problema, adotou-se o método de contexto estrito (*grounded prompt*):

1. **Contexto Aberto no Workspace:** O arquivo DDL (`banco_salao.sql`) permanece aberto na sessão do editor, permitindo que a extensão do Copilot injete o esquema na janela de atenção do modelo.
2. **Instrução de Função (Role Instruction):** Define-se explicitamente o papel do assistente e a base semântica das restrições:

```text
Atue como um DBA especialista em SQL ANSI. Considere estritamente o esquema relacional do arquivo banco_salao.sql (tabelas: categorias, servicos, clientes, agendamentos, itens_agendamento). Não invente colunas inexistentes. Escreva uma consulta SQL para resolver o seguinte problema de negócio: [...]
```

### 3.2. Estudo de Caso de Consulta: Volume Mensal de Procedimentos Capilares

* **Problema:** Quantos clientes distintos realizaram serviços do setor de Cabelo no mês corrente?
* **Consulta SQL produzida e validada:**

```sql
SELECT 
    COUNT(DISTINCT a.id_cliente) AS total_clientes_unicos,
    MONTH(a.data_agendamento) AS mes_referencia
FROM agendamentos a
INNER JOIN itens_agendamento ia ON a.id_agendamento = ia.id_agendamento
INNER JOIN servicos s ON ia.id_servico = s.id_servico
INNER JOIN categorias c ON s.id_categoria = c.id_categoria
WHERE c.nome = 'Cabelo'
  AND MONTH(a.data_agendamento) = MONTH(CURRENT_DATE())
  AND YEAR(a.data_agendamento) = YEAR(CURRENT_DATE())
GROUP BY MONTH(a.data_agendamento);
```

**Análise técnica:** O Copilot realizou com sucesso uma junção tripla (`INNER JOIN`), respeitou a chave estrangeira em cascata, aplicou a função agregadora `COUNT(DISTINCT)` para evitar duplicidade de contagem de clientes com múltiplos serviços e utilizou funções temporais para filtragem dinâmica.

---

## 4. Da Camada de Dados à Interface de Baixo Custo

Um projeto de tecnologia só cumpre seu papel social quando é utilizável por seus beneficiários. No contexto de salões de beleza de bairro, barreiras financeiras (assinaturas mensais caras de softwares de agendamento) e barreiras técnicas (servidores locais, ambientes Docker) inviabilizam a modernização.

Por essa razão, desenvolveu-se uma interface gráfica desacoplada em HTML5, CSS3 e JavaScript Vanilla:

* **Zero Dependências de Servidor:** Execução estática puramente *client-side*. Pode ser hospedada gratuitamente em provedores estáticos (Netlify, GitHub Pages, Vercel).
* **Configurador Reativo de Unhas:** Cálculo dinâmico em tempo real de matrizes de preço:
  $$\text{Valor Final} = \text{Preço Base}(\text{Região}) + \text{Acréscimo}(\text{Técnica}) + \text{Acréscimo}(\text{Acabamento})$$
* **Integração Operacional via WhatsApp:** Em vez de exigir infraestrutura de envio de SMS ou banco de autenticação pago, os dados preenchidos no formulário são codificados em uma URL estruturada (`wa.me`) que transfere o agendamento já totalizado para o canal de comunicação natural do negócio.

---

## 5. Resultados e Conclusão

A abordagem adotada demonstrou que:

1. **Contextos Reais Aceleram a Curva de Aprendizado:** Substituir bases sintéticas desconexas por regras de negócio tangíveis força o desenvolvedor a lidar com cenários complexos (chaves compostas, relacionamentos N:M, tratamento de valores decimais e datas).
2. **LLMs são Ferramentas de Produtividade, não de Substituição:** O Microsoft Copilot se mostrou altamente eficaz na escrita e otimização de consultas SQL complexas, desde que o desenvolvedor domine os princípios de modelagem e forneça o esquema de dados de forma inequívoca.
3. **Sistemas Úteis Podem Ser Simples e Baratos:** É possível entregar uma solução corporativa viável e funcional para pequenos comércios combinando modelagem sólida com interfaces web estáticas e sem custo de manutenção.

---

## Referências

* DATE, C. J. *Introdução a Sistemas de Bancos de Dados*. Elsevier, 2004.
* SILBERSCHATZ, A.; KORTH, H. F.; SUDARSHAN, S. *Sistema de Banco de Dados*. Pearson, 2012.
* MICROSOFT. *GitHub Copilot Documentation: Best practices for prompt engineering*. Disponível em: <https://docs.github.com>.
* DIGITAL INNOVATION ONE (DIO). *Trilha Bradesco: Agentes de IA do Zero à Prática*. 2026.
