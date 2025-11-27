CREATE TABLE Marca (
    marca_id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    pais_origem VARCHAR(150),
    descricao TEXT
);

INSERT INTO Marca (nome, pais_origem, descricao) VALUES
('Dior', 'França', 'Marca de luxo conhecida pela linha Sauvage.'),
('Chanel', 'França', 'Clássica e refinada, criadora do icônico Chanel Nº5.'),
('Paco Rabanne', 'Espanha', 'Perfumes intensos e modernos.'),
('Carolina Herrera', 'Venezuela/EUA', 'Criadora da linha Good Girl.'),
('Amoauge', 'Omã', 'Perfumes de alta produção feita no Oriente Médio.'),
('Nasomatto', 'Amsterdã/Itália', 'Perfume Ultra Niche com exclusividade e cheiro exótico');

CREATE TABLE Categoria (
    categoria_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

INSERT INTO Categoria (nome) VALUES
('Eau de Parfum'),
('Eau de Toilette'),
('Parfum'),
('Body Mist'),
('Parfum'),
('Extrait de Parfum');

CREATE TABLE Perfume (
    perfume_id SERIAL PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    marca_id INT NOT NULL,
    categoria_id INT NOT NULL,
    tamanho_ml INT NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    data_lancamento DATE,
    descricao TEXT,
    FOREIGN KEY (marca_id) REFERENCES Marca(marca_id),
    FOREIGN KEY (categoria_id) REFERENCES Categoria(categoria_id)
);

INSERT INTO Perfume (nome, marca_id, categoria_id, tamanho_ml, preco, data_lancamento, descricao)
VALUES
('Sauvage', 1, 1, 100, 499.90, '2015-01-01', 'Aromático fresco com notas de bergamota e ambroxan.'),
('Chanel Nº5', 2, 3, 100, 899.90, '1921-01-01', 'Clássico floral aldeídico.'),
('1 Million', 3, 1, 100, 429.90, '2008-01-01', 'Doce, quente e especiado.'),
('Good Girl', 4, 1, 80, 599.90, '2016-01-01', 'Floral oriental com cacau e jasmim.'),
('Interlude Black Iris Amouage', 3, 5, 100, 1998.23, '2020-01-12', 'Folha de Violeta, Alecrim e Bergamota'),
('Pardon', 3, 5, 80, 1345.65, '2011-02-01', 'Chocolate amargo, Fava Tonka e Canela.');

CREATE TABLE Estoque (
    estoque_id SERIAL PRIMARY KEY,
    perfume_id INT NOT NULL,
    quantidade INT NOT NULL,
    localizacao VARCHAR(255),
    data_ultima_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (perfume_id) REFERENCES Perfume(perfume_id)
);

INSERT INTO Estoque (perfume_id, quantidade, localizacao)
VALUES
(1, 40, 'Renner'),
(2, 25, 'Top Internacional'),
(3, 60, 'Riachuelo, Renner, C&A'),
(4, 80, 'Sephora'),
(5, 20 ,'Neeche House'),
(6, 15 ,'Leloyn Parfum');

CREATE TABLE Usuario (
    usuario_id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(200) UNIQUE NOT NULL,
    telefone VARCHAR(20)
);


INSERT INTO Usuario (nome, email, telefone) VALUES
('Paulo Renato O Turbinado', 'Paulo.FoguetaoTurbina45@email.com', '92-99852-0011'),
('Mariana Silva Véia do Programa', 'VelhaDoPrograma234@gmail.com', '11-99988-7766'),
('João Pedro Zé Mão de Vaca', 'JoaoVagaba.PedrocaPedra34@email.com', '21-98877-6655'),
('Ana Beatriz Teta de Melancia', 'Ana.MelanciaCabeluda78@email.com', '83-99811-2233'),
('José Das Pera Vencida', 'ZeDoLimão.Podre324@gmail.com', '71-98342-8762'),
('Daniella Caminhoneira', 'DelicadosaCaminhoneira.Caminhoes23@gmail.com', '23-98374-2123');


CREATE TABLE Venda (
    venda_id SERIAL PRIMARY KEY,
    usuario_id INT NOT NULL,
    data_venda TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(12,2),
    FOREIGN KEY (usuario_id) REFERENCES Usuario(usuario_id)
);

INSERT INTO Venda (usuario_id, total)
VALUES
(1, 0),
(2, 0),
(3, 0),
(4, 0),
(5, 0),
(6, 0);


CREATE OR REPLACE FUNCTION recalcular_total_venda()
RETURNS TRIGGER AS $$
DECLARE
    v_venda_id INTEGER;
BEGIN
    -- Determina qual venda_id usar baseado na operação
    IF TG_OP = 'DELETE' THEN
        v_venda_id := OLD.venda_id;
    ELSE
        v_venda_id := NEW.venda_id;
    END IF;

    -- Recalcula o total da venda
    UPDATE Venda 
    SET total = (
        SELECT COALESCE(SUM(quantidade * preco_unitario), 0)
        FROM venda_item 
        WHERE venda_id = v_venda_id
    )
    WHERE venda_id = v_venda_id;

    -- Retorna o valor apropriado baseado na operação
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Criação da Trigger
DROP TRIGGER IF EXISTS trg_recalcular_total ON venda_item;
CREATE TRIGGER trg_recalcular_total
    AFTER INSERT OR UPDATE OR DELETE ON venda_item
    FOR EACH ROW
    EXECUTE FUNCTION recalcular_total_venda();


--Criação da Tabela Venda_Item
CREATE TABLE Venda_Item (
    item_id SERIAL PRIMARY KEY,
    venda_id INT NOT NULL,
    perfume_id INT NOT NULL,
    usuario_id INT not null,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2),
    FOREIGN KEY (venda_id) REFERENCES venda(venda_id),
    FOREIGN KEY (perfume_id) references perfume(perfume_id),
    FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id)
);

INSERT INTO Venda_Item (venda_id, perfume_id, usuario_id, quantidade, preco_unitario) VALUES
(1, 1, 1, 1, 499.90),  
(1, 2, 1, 1, 429.90);  
SELECT * FROM Venda;

INSERT INTO Venda_Item (venda_id, perfume_id, usuario_id, quantidade, preco_unitario) VALUES
(2, 4, 2, 1, 599.90),  
(2, 3, 2, 1, 899.90);  
SELECT * FROM Venda;

INSERT INTO Venda_Item (venda_id, perfume_id, usuario_id, quantidade, preco_unitario) VALUES
(3, 2, 3, 1, 429.90), 
(3, 1, 3, 1, 499.90);  
SELECT * FROM Venda;

INSERT INTO Venda_Item (venda_id, perfume_id, usuario_id, quantidade, preco_unitario) values
(4, 5, 4, 2, 1998.23),
(4, 2, 1, 1, 499.90);
SELECT * FROM Venda;

INSERT INTO Venda_Item (venda_id, perfume_id, usuario_id, quantidade, preco_unitario) VALUES
(5, 6, 5, 1, 1345.65),
(5, 1, 1, 1, 499.90);
SELECT * FROM Venda;

INSERT INTO Venda_Item (venda_id, perfume_id, usuario_id, quantidade, preco_unitario) VALUES
(6, 2, 6, 4, 429.90),
(5, 6, 6, 2, 1345.65);
SELECT * FROM Venda;


--Criação da tabela Avaliação;
CREATE TABLE Avaliacao (
    avaliacao_id SERIAL PRIMARY KEY,
    usuario_id INT NOT NULL,
    perfume_id INT NOT NULL,
    nota INT NOT NULL CHECK (nota >= 1 AND nota <= 5),
    comentario TEXT,
    status VARCHAR(20) DEFAULT 'ativo' CHECK (status IN ('ativo', 'inativo', 'pendente')),
    likes INT DEFAULT 0,
    FOREIGN KEY (usuario_id) REFERENCES usuario(usuario_id) ON DELETE CASCADE,
    FOREIGN KEY (perfume_id) REFERENCES perfume(perfume_id) ON DELETE CASCADE,
    UNIQUE(usuario_id, perfume_id)
);

-- Inserir uma avaliação inicial
INSERT INTO Avaliacao (usuario_id, perfume_id, nota, comentario) 
VALUES (4, 6, 5, 'O meu Nicho mais TOP!');

-- Atualizar apenas o comentário
UPDATE Avaliacao 
SET comentario = 'Perfume excelente! A duração é incrível.'
WHERE usuario_id = 1 AND perfume_id = 1;

-- Atualizar apenas a nota
UPDATE Avaliacao 
SET nota = 4
WHERE usuario_id = 1 AND perfume_id = 1;

-- Atualizar ambos
UPDATE Avaliacao 
SET nota = 5, comentario = 'Perfeito! Nota máxima merecida.'
WHERE usuario_id = 1 AND perfume_id = 1;


CREATE OR REPLACE PROCEDURE atualizar_avaliacao(
    p_usuario_id INT,
    p_perfume_id INT,
    p_nova_nota INT DEFAULT NULL,
    p_novo_comentario TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Avaliacao 
    SET 
        nota = COALESCE(p_nova_nota, nota),
        comentario = COALESCE(p_novo_comentario, comentario)
    WHERE usuario_id = p_usuario_id AND perfume_id = p_perfume_id;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Avaliação não encontrada para este usuário e perfume';
    END IF;
END;
$$;

-- Atualizar apenas o comentário
CALL atualizar_avaliacao(1, 1, NULL, 'Sencional o Cheiro!');

-- Atualizar apenas a nota
CALL atualizar_avaliacao(1, 1, 5, NULL);

-- Atualizar ambos
CALL atualizar_avaliacao(2, 2, 2, 'Pódi demais, cheiro de ex puro!');


SELECT 
    p.nome as perfume,
    a.nota,
    a.comentario,
    a.likes
FROM Avaliacao a
JOIN perfume p ON a.perfume_id = p.perfume_id
WHERE a.usuario_id = 1;

-- Dar like em uma avaliação
UPDATE Avaliacao SET likes = likes + 1 WHERE avaliacao_id = 1;


-- Deletar apenas o texto do comentário, mantém a nota
UPDATE Avaliacao 
SET comentario = NULL 
WHERE usuario_id = 1 AND perfume_id = 1;

-- Ou usando a procedure
CREATE OR REPLACE PROCEDURE deletar_comentario_avaliacao(
    p_usuario_id INT,
    p_perfume_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE Avaliacao 
    SET comentario = NULL
    WHERE usuario_id = p_usuario_id AND perfume_id = p_perfume_id;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Avaliação não encontrada para este usuário e perfume';
    END IF;
END;
$$;

-- Usando a procedure
CALL deletar_comentario_avaliacao(1, 1);


-- Deletar a avaliação inteira (nota e comentário)
DELETE FROM Avaliacao 
WHERE usuario_id = 1 AND perfume_id = 1;

-- Procedure para deletar avaliação completa
CREATE OR REPLACE PROCEDURE deletar_avaliacao_completa(
    p_usuario_id INT,
    p_perfume_id INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM Avaliacao 
    WHERE usuario_id = p_usuario_id AND perfume_id = p_perfume_id;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Avaliação não encontrada para este usuário e perfume';
    END IF;
END;
$$;

-- Usando a procedure
CALL deletar_avaliacao_completa(1, 1);






