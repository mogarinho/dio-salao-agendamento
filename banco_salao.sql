-- ==============================================================================
-- PROJETO DIO: Agentes de IA do Zero à Prática
-- CURSO: Utilizando Microsoft Copilot para escrever consultas SQL
-- TEMA: Banco de Dados de Agendamento - Salão de Beleza & Estética
-- ==============================================================================

-- 1. CRIAÇÃO DAS TABELAS (DDL)
-- ------------------------------------------------------------------------------

-- Tabela de Categorias Principais (Unhas, Cabelo, Rosto, Spa)
CREATE TABLE IF NOT EXISTS categorias (
    id_categoria INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    descricao VARCHAR(255)
);


-- Tabela de Serviços detalhados com valores
CREATE TABLE IF NOT EXISTS servicos (
    id_servico INT PRIMARY KEY AUTO_INCREMENT,
    id_categoria INT NOT NULL,
    subcategoria VARCHAR(50) NOT NULL, -- Ex: Tintura, Corte, Procedimento, Micropigmentação
    nome_servico VARCHAR(100) NOT NULL,
    tipo_variacao VARCHAR(100),       -- Ex: Com Descoloração, Sem Escova, Fibra de Vidro
    nivel_acabamento VARCHAR(50),     -- Ex: Simples, Normais, Extravagantes
    preco DECIMAL(10, 2) NOT NULL,
    tempo_estimado_min INT NOT NULL,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

-- Tabela de Clientes
CREATE TABLE IF NOT EXISTS clientes (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Agendamentos
CREATE TABLE IF NOT EXISTS agendamentos (
    id_agendamento INT PRIMARY KEY AUTO_INCREMENT,
    id_cliente INT NOT NULL,
    data_agendamento DATE NOT NULL,
    horario_agendamento TIME NOT NULL,
    status VARCHAR(30) DEFAULT 'Confirmado', -- Confirmado, Concluído, Cancelado
    observacoes TEXT,
    valor_total DECIMAL(10, 2) NOT NULL,
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

-- Tabela Associativa: Itens do Agendamento (Muitos serviços por agendamento)
CREATE TABLE IF NOT EXISTS itens_agendamento (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    id_agendamento INT NOT NULL,
    id_servico INT NOT NULL,
    preco_cobrado DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_agendamento) REFERENCES agendamentos(id_agendamento),
    FOREIGN KEY (id_servico) REFERENCES servicos(id_servico)
);

-- ==============================================================================
-- 2. CARGA DE DADOS (DML)
-- ==============================================================================

-- Categorias Principais
INSERT INTO categorias (id_categoria, nome, descricao) VALUES
(1, 'Unhas', 'Alongamentos, esmaltações, manicure e pedicure'),
(2, 'Cabelo', 'Cortes, tinturas com/sem descoloração e procedimentos capilares'),
(3, 'Rosto', 'Design facial, cílios, limpeza de pele e micropigmentação'),
(4, 'Spa', 'Terapias corporais, drenagens, massagens e bem-estar');

-- ------------------------------------------------------------------------------
-- SERVIÇOS: UNHAS
-- (Manicure, Pedicure, Ambos / Alongamentos: Fibra, Tips, F1, Banho Gel / Estilos)
-- ------------------------------------------------------------------------------
INSERT INTO servicos (id_categoria, subcategoria, nome_servico, tipo_variacao, nivel_acabamento, preco, tempo_estimado_min) VALUES
-- Só Manicure
(1, 'Manicure', 'Manicure Tradicional', 'Sem Alongamento', 'Simples', 50.00, 55),
(1, 'Manicure', 'Alongamento Fibra de Vidro', 'Fibra de Vidro', 'Simples', 145.00, 120),
(1, 'Manicure', 'Alongamento Fibra de Vidro', 'Fibra de Vidro', 'Normais', 160.00, 130),
(1, 'Manicure', 'Alongamento Fibra de Vidro', 'Fibra de Vidro', 'Extravagantes', 175.00, 150),
(1, 'Manicure', 'Alongamento Gel na Tips', 'Gel na Tips', 'Simples', 130.00, 110),
(1, 'Manicure', 'Alongamento Gel na Tips', 'Gel na Tips', 'Normais', 145.00, 120),
(1, 'Manicure', 'Alongamento Gel na Tips', 'Gel na Tips', 'Extravagantes', 160.00, 140),
(1, 'Manicure', 'Alongamento Modelo F1', 'Modelo F1', 'Simples', 135.00, 100),
(1, 'Manicure', 'Alongamento Modelo F1', 'Modelo F1', 'Normais', 150.00, 110),
(1, 'Manicure', 'Alongamento Modelo F1', 'Modelo F1', 'Extravagantes', 165.00, 130),
(1, 'Manicure', 'Banho de Gel', 'Banho de Gel', 'Simples', 105.00, 80),
(1, 'Manicure', 'Banho de Gel', 'Banho de Gel', 'Normais', 120.00, 90),
(1, 'Manicure', 'Banho de Gel', 'Banho de Gel', 'Extravagantes', 135.00, 100),

-- Só Pedicure
(1, 'Pedicure', 'Pedicure Tradicional', 'Sem Alongamento', 'Simples', 40.00, 45),
(1, 'Pedicure', 'Pedicure com Banho de Gel', 'Banho de Gel', 'Simples', 105.00, 70),
(1, 'Pedicure', 'Spa dos Pés Tradicional', 'Esfoliação e Hidratação', 'Simples', 60.00, 45),

-- Manicure + Pedicure Juntos
(1, 'Combo Manicure e Pedicure', 'Combo Tradicional Pé e Mão', 'Sem Alongamento', 'Simples', 75.00, 80),
(1, 'Combo Manicure e Pedicure', 'Mão Fibra de Vidro + Pedicure Tradicional', 'Fibra de Vidro', 'Simples', 180.00, 150),
(1, 'Combo Manicure e Pedicure', 'Mão Fibra de Vidro + Pedicure Tradicional', 'Fibra de Vidro', 'Normais', 195.00, 160),
(1, 'Combo Manicure e Pedicure', 'Mão Fibra de Vidro + Pedicure Tradicional', 'Fibra de Vidro', 'Extravagantes', 210.00, 180),
(1, 'Combo Manicure e Pedicure', 'Mão Gel na Tips + Pedicure Tradicional', 'Gel na Tips', 'Simples', 165.00, 140),
(1, 'Combo Manicure e Pedicure', 'Mão Modelo F1 + Pedicure Tradicional', 'Modelo F1', 'Simples', 170.00, 130),
(1, 'Combo Manicure e Pedicure', 'Mão Banho de Gel + Pedicure Tradicional', 'Banho de Gel', 'Simples', 140.00, 110);

-- ------------------------------------------------------------------------------
-- SERVIÇOS: CABELO
-- (Tintura: Descoloração vs Sem Descoloração / Corte: c/ ou s/ escova / Procedimentos)
-- ------------------------------------------------------------------------------
INSERT INTO servicos (id_categoria, subcategoria, nome_servico, tipo_variacao, nivel_acabamento, preco, tempo_estimado_min) VALUES
-- Tintura: Com Descoloração
(2, 'Tintura', 'Mechas / Luzes', 'Com Descoloração', 'Técnica Balayage', 290.00, 240),
(2, 'Tintura', 'Retoque de Descoloração', 'Com Descoloração', 'Raiz até 3cm', 170.00, 150),
(2, 'Tintura', 'Descoloração Global', 'Com Descoloração', 'Cabelo Inteiro', 380.00, 300),
(2, 'Tintura', 'Descoloração de Pontas (Californianas)', 'Com Descoloração', 'Degradê de Pontas', 190.00, 160),

-- Tintura: Sem Descoloração
(2, 'Tintura', 'Coloração Global', 'Sem Descoloração', 'Cabelo Inteiro', 140.00, 90),
(2, 'Tintura', 'Retoque de Raiz', 'Sem Descoloração', 'Apenas Raiz', 90.00, 60),

-- Corte
(2, 'Corte', 'Lavar + Cortar (Sem Escovar)', 'Sem Escova', 'Secagem Básica', 65.00, 45),
(2, 'Corte', 'Lavar + Cortar + Escovar', 'Com Escova', 'Escova Modelada', 105.00, 75),
(2, 'Corte', 'Lavar e Escovar', 'Com Escova', 'Sem Corte', 55.00, 40),

-- Procedimentos
(2, 'Procedimentos', 'Escova Progressiva Orgânica', 'Alinhamento Térmico', 'Sem Formol', 220.00, 180),
(2, 'Procedimentos', 'Botox Capilar Anti-Frizz', 'Reposição de Massa', 'Redução de Frizz', 140.00, 120),
(2, 'Procedimentos', 'Cronograma Capilar (Sessão)', 'Tratamento Trifásico', 'Nutrição/Reconstrução', 120.00, 90);

