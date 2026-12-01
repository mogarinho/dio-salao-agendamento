-- Consultas de exemplo para o banco de dados do salao de beleza.

-- 1. Listar os servicos com suas categorias e precos.
SELECT
    c.nome AS categoria,
    s.subcategoria,
    s.nome_servico,
    s.tipo_variacao,
    s.nivel_acabamento,
    s.preco,
    s.tempo_estimado_min
FROM servicos AS s
INNER JOIN categorias AS c ON c.id_categoria = s.id_categoria
ORDER BY c.nome, s.nome_servico, s.preco;


-- 2. Encontrar servicos com preco de ate R$ 150,00.
SELECT
    nome_servico,
    preco,
    tempo_estimado_min
FROM servicos
WHERE preco <= 150.00
ORDER BY preco, nome_servico;

-- 3. Consultar a agenda com os dados dos clientes.
SELECT
    a.data_agendamento,
    a.horario_agendamento,
    c.nome AS cliente,
    c.telefone,
    a.status,
    a.valor_total
FROM agendamentos AS a
INNER JOIN clientes AS c ON c.id_cliente = a.id_cliente
ORDER BY a.data_agendamento, a.horario_agendamento;

-- 4. Detalhar os servicos incluidos em cada agendamento.
SELECT
    a.id_agendamento,
    a.data_agendamento,
    a.horario_agendamento,
    c.nome AS cliente,
    s.nome_servico,
    ia.preco_cobrado
FROM agendamentos AS a
INNER JOIN clientes AS c ON c.id_cliente = a.id_cliente
INNER JOIN itens_agendamento AS ia ON ia.id_agendamento = a.id_agendamento
INNER JOIN servicos AS s ON s.id_servico = ia.id_servico
ORDER BY a.data_agendamento, a.horario_agendamento, s.nome_servico;

-- 5. Contar quantos servicos existem em cada categoria.
SELECT
    c.nome AS categoria,
    COUNT(s.id_servico) AS quantidade_servicos
FROM categorias AS c
LEFT JOIN servicos AS s ON s.id_categoria = c.id_categoria
GROUP BY c.id_categoria, c.nome
ORDER BY c.nome;

-- 6. Exibir o total de agendamentos e o valor agendado por cliente.
SELECT
    c.nome AS cliente,
    COUNT(a.id_agendamento) AS quantidade_agendamentos,
    COALESCE(SUM(a.valor_total), 0.00) AS valor_total_agendado
FROM clientes AS c
LEFT JOIN agendamentos AS a ON a.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY valor_total_agendado DESC, c.nome;
