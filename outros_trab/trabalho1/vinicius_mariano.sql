DROP TABLE IF EXISTS viagem;
CREATE TABLE aluno (
    id_aluno SERIAL PRIMARY KEY,          
    nome VARCHAR(100) NOT NULL,           
    cpf VARCHAR(15) UNIQUE NOT NULL,     
    tipo_sanguineo VARCHAR(5),            
    endereco VARCHAR(150),                
    instituicao VARCHAR(100),             
    cidade_origem VARCHAR(50)             
);

DROP TABLE IF EXISTS empresa_transporte;
CREATE TABLE empresa_transporte (
    id_empresa SERIAL PRIMARY KEY,        
    nome_empresa VARCHAR(100) NOT NULL,
    telefone_contato VARCHAR(15) NOT NULL
);

DROP TABLE IF EXISTS motorista;
CREATE TABLE motorista (
    id_motorista SERIAL PRIMARY KEY,      
    nome_motorista VARCHAR(50),
    cnh VARCHAR(20) UNIQUE NOT NULL,
    id_empresa INT REFERENCES empresa_transporte(id_empresa)
);

DROP TABLE IF EXISTS linha_onibus;
CREATE TABLE linha_onibus (
    id_linha SERIAL PRIMARY KEY,          
    nome_linha VARCHAR(50) NOT NULL,
    horario_previsto_saida TIME NOT NULL,
    horario_previsto_chegada TIME NOT NULL,
    id_empresa INT REFERENCES empresa_transporte(id_empresa)
);

DROP TABLE IF EXISTS viagem;
CREATE TABLE viagem (
    id_viagem SERIAL PRIMARY KEY,        
    data_viagem DATE NOT NULL,
    horario_real_saida TIME,
    horario_real_chegada TIME,
    status VARCHAR(20),
    id_aluno INT REFERENCES aluno(id_aluno),
    id_linha INT REFERENCES linha_onibus(id_linha),
    id_motorista INT REFERENCES motorista(id_motorista)
);

INSERT INTO empresa_transporte (nome_empresa, telefone_contato) VALUES 
('Clewis', '(67) 3333-1234'),        
('Lucas Tur', '(67) 3444-5678'),    
('Cruzeiro do Sul', '(67) 3555-9012'),     
('Viação Adamantina', '(18) 3222-1111'),   
('Eucatur', '(45) 3000-2222');            

INSERT INTO aluno (nome, cpf, tipo_sanguineo, endereco, instituicao, cidade_origem) VALUES 
('Vinícius Guerra Mariano', '000.111.222-33', 'O+', 'Rua 33, 315', 'IFMS', 'Ilha Solteira'),  
('Henrique Molera', '111.222.333-44', 'A-', 'Av. Brasil, 500', 'IFMS', 'Ilha Solteira'),
('Carluxo da Silva', '222.333.444-55', 'B+', 'Rua das Flores, 20', 'IFMS', 'Ilha Solteira'),
('Philip Okachina', '333.444.555-66', 'AB+', 'Rua do Comércio, 88', 'IFMS', 'Ilha Solteira'),
('Ana Costa', '444.555.666-77', 'O-', 'Av. Presidente Vargas, 1000', 'UFMS', 'Itapura');

INSERT INTO motorista (nome_motorista, cnh, id_empresa) VALUES 
('Jose Bandeira', '12345678901', 1),      
('Johnatan Silveira', '09876543210', 1),     
('Jose Nicolau', '11223344556', 2),    
('Daniel da Silva', '99887766554', 3),      
('Marcos Belmonte', '55443322110', 4);     

INSERT INTO linha_onibus (nome_linha, horario_previsto_saida, horario_previsto_chegada, id_empresa) VALUES 
('Rota Manhã Estudante', '06:40:00', '07:45:00', 1),   
('Rota Almoço Retorno', '12:50:00', '14:00:00', 1),    
('Rota Tarde Ida', '12:45:00', '14:00:00', 2),          
('Rota Noite Retorno', '22:40:00', '23:50:00', 2),     
('Rota Extra Noite Retorno', '23:30:00', '00:30:00', 3);

INSERT INTO viagem (data_viagem, horario_real_saida, horario_real_chegada, status, id_aluno, id_linha, id_motorista) VALUES 
-- DIA 01
('2025-06-01', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-01', '12:05:00', '13:20:00', 'Atrasado', 1, 2, 2),
-- DIA 02
('2025-06-02', '06:00:00', '07:12:00', 'Adiantado', 1, 1, 1),
('2025-06-02', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2),
-- DIA 03 
('2025-06-03', '06:05:00', '07:20:00', 'Atrasado', 1, 1, 2),
('2025-06-03', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2),
-- DIA 04
('2025-06-04', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-04', '12:00:00', '13:15:00', 'Lotado', 1, 2, 2),
-- DIA 05
('2025-06-05', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-05', '12:10:00', '13:30:00', 'Muito Atrasado', 1, 2, 2),
-- DIA 06
('2025-06-06', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-06', '12:00:00', '13:15:00', 'No Horário', 1, 2, 1),
-- DIA 07
('2025-06-07', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-07', '12:00:00', '13:15:00', 'No Horário', 1, 2, 1),
-- DIA 08
('2025-06-08', '06:00:00', '07:15:00', 'Lotado', 1, 1, 1),
('2025-06-08', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2),
-- DIA 09
('2025-06-09', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-09', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2),
-- DIA 10
('2025-06-10', '06:15:00', '07:30:00', 'Quebrou', 1, 1, 1), 
('2025-06-10', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2),
-- DIA 11 
('2025-06-11', '11:30:00', '12:45:00', 'No Horário', 1, 3, 3),
('2025-06-11', '22:40:00', '23:50:00', 'No Horário', 1, 4, 3),
-- DIA 12
('2025-06-12', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-12', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2),
-- DIA 13
('2025-06-13', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-13', '12:00:00', '13:15:00', 'Lotado', 1, 2, 2),
-- DIA 14
('2025-06-14', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-14', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2),
-- DIA 15 
('2025-06-15', '06:00:00', '07:15:00', 'No Horário', 1, 1, 1),
('2025-06-15', '12:00:00', '13:15:00', 'No Horário', 1, 2, 2);

UPDATE viagem SET id_aluno = FLOOR(RANDOM() * 5 + 1)::INT;

-- CONSULTA 1: Relatório Geral (JOIN de 5 Tabelas)
SELECT 
    v.data_viagem,
    v.status,
    a.nome AS nome_aluno,
    l.nome_linha,
    m.nome_motorista,
    e.nome_empresa
FROM 
    viagem AS v
JOIN 
    aluno AS a ON v.id_aluno = a.id_aluno
JOIN 
    linha_onibus AS l ON v.id_linha = l.id_linha
JOIN 
    motorista AS m ON v.id_motorista = m.id_motorista
JOIN 
    empresa_transporte AS e ON m.id_empresa = e.id_empresa;

-- CONSULTA 2: Relatório de Problemas (Filtro WHERE)
SELECT 
    v.data_viagem,
    v.horario_real_chegada,
    v.status AS problema_identificado,
    l.nome_linha,
    m.nome_motorista
FROM 
    viagem AS v
JOIN 
    linha_onibus AS l ON v.id_linha = l.id_linha
JOIN 
    motorista AS m ON v.id_motorista = m.id_motorista
WHERE 
    v.status <> 'No Horário'
ORDER BY 
    v.data_viagem;