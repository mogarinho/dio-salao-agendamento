# 💅 Guia Prático: Usando o Microsoft Copilot para Consultas SQL (Salão de Beleza)

Este guia foi criado especialmente para você concluir a atividade da DIO (**"Utilizando Microsoft Copilot para escrever consultas SQL"**) sem precisar de inglês e sem usar o tema de Pokémon, utilizando o nosso **Banco de Dados do Salão de Beleza & Spa**.

---

## 📌 1. Como fornecer o contexto para o Microsoft Copilot

Abra o **Microsoft Copilot** (seja na web em `copilot.microsoft.com` ou na extensão do VS Code/Edge) e cole este comando inicial em português:

```text
Você é um especialista em banco de dados SQL. Analise as tabelas abaixo de um Salão de Beleza:

1. categorias (id_categoria, nome, descricao)
2. servicos (id_servico, id_categoria, subcategoria, nome_servico, tipo_variacao, nivel_acabamento, preco, tempo_estimado_min)
3. clientes (id_cliente, nome, telefone, data_cadastro)
4. agendamentos (id_agendamento, id_cliente, data_agendamento, horario_agendamento, status, observacoes, valor_total)
5. itens_agendamento (id_item, id_agendamento, id_servico, preco_cobrado)

Com base nessas tabelas, escreva consultas SQL em português para as perguntas que vou fazer a seguir.
```

---

## 🎯 2. Perguntas e Prompts para pedir ao Copilot (Com o SQL Esperado)

### 🔹 Exercício 1: Filtrar serviços de cabelo por preço
* **O que pedir ao Copilot:**
  > *"Escreva uma consulta SQL para listar o nome do serviço, o tipo de variação e o preço de todos os serviços da categoria 'Cabelo' que custam menos de R$ 150, ordenando do mais barato para o mais caro."*

* **Consulta SQL gerada:**
```sql
SELECT 
    s.nome_servico, 
    s.tipo_variacao, 
    s.preco 
FROM servicos s
INNER JOIN categorias c ON s.id_categoria = c.id_categoria
WHERE c.nome = 'Cabelo' AND s.preco < 150.00
ORDER BY s.preco ASC;
```

---

### 🔹 Exercício 2: Comparar serviços de unhas (Fibra de Vidro vs Gel na Tips)
* **O que pedir ao Copilot:**
  > *"Escreva uma consulta SQL que mostre todos os serviços de Unhas que usam 'Fibra de Vidro' ou 'Gel na Tips', exibindo o nome, subcategoria, acabamento e o valor."*

* **Consulta SQL gerada:**
```sql
SELECT 
    subcategoria, 
    tipo_variacao AS tecnica, 
    nivel_acabamento, 
    preco 
FROM servicos
WHERE tipo_variacao IN ('Fibra de Vidro', 'Gel na Tips')
ORDER BY tipo_variacao, preco ASC;
```

---

### 🔹 Exercício 3: Identificar a diferença de preço com ou sem escova no corte
* **O que pedir ao Copilot:**
  > *"Quero uma consulta SQL que selecione os serviços de corte de cabelo que têm escova comparados aos que não têm escova, mostrando a diferença de valores."*

* **Consulta SQL gerada:**
```sql
SELECT 
    nome_servico, 
    tipo_variacao, 
    nivel_acabamento, 
    preco 
FROM servicos
WHERE subcategoria = 'Corte';
```

---

### 🔹 Exercício 4: Listar as Micropigmentações faciais
* **O que pedir ao Copilot:**
  > *"Faça um SELECT para buscar apenas os procedimentos de Micropigmentação (Labial e Sobrancelha) com o tempo estimado em minutos e o valor."*

* **Consulta SQL gerada:**
```sql
SELECT 
    nome_servico, 
    tipo_variacao, 
    tempo_estimado_min, 
    preco 
FROM servicos
WHERE subcategoria = 'Micropigmentação';
```

---

### 🔹 Exercício 5: Relatório de Agendamentos com Clientes (INNER JOIN)
* **O que pedir ao Copilot:**
  > *"Crie uma consulta com JOIN entre clientes e agendamentos que mostre o nome da cliente, telefone, data do agendamento, horário e o valor total agendado."*

* **Consulta SQL gerada:**
```sql
SELECT 
    c.nome AS cliente,
    c.telefone,
    a.data_agendamento,
    a.horario_agendamento,
    a.valor_total,
    a.status
FROM agendamentos a
INNER JOIN clientes c ON a.id_cliente = c.id_cliente
ORDER BY a.data_agendamento, a.horario_agendamento;
```

---

### 🔹 Exercício 6: Faturamento total por Categoria (GROUP BY e SUM)
* **O que pedir ao Copilot:**
  > *"Crie uma consulta que agrupe por categoria e traga a quantidade de serviços disponíveis e a média de preço de cada categoria."*

* **Consulta SQL gerada:**
```sql
SELECT 
    c.nome AS categoria,
    COUNT(s.id_servico) AS total_servicos_cadastrados,
    ROUND(AVG(s.preco), 2) AS preco_medio,
    MIN(s.preco) AS menor_preco,
    MAX(s.preco) AS maior_preco
FROM categorias c
LEFT JOIN servicos s ON c.id_categoria = s.id_categoria
GROUP BY c.id_categoria, c.nome;
```

---

## 🌐 3. Como abrir o Sistema no Navegador

1. Vá até a pasta onde os arquivos foram criados: `c:\Users\mieno\Downloads\dio-agent-main`
2. Dê **dois cliques** no arquivo `index.html`.
3. Ele abrirá instantaneamente em qualquer navegador (Google Chrome, Edge, Firefox, Brave).
4. Você poderá:
   - Alternar entre as abas **Unhas, Cabelo, Rosto e Spa**.
   - Testar o personalizador de unhas (calculando os valores na hora).
   - Testar os cortes (com/sem escova) e tinturas (com/sem descoloração).
   - Fazer agendamentos e ver a confirmação com botão de WhatsApp!
   - Clicar no botão **"Ver Código SQL"** para ver e copiar os comandos para o curso da DIO.
