-- =========================================================
-- Secretaria Digital - FATEC Araraquara
-- Script de geração do banco de dados (MySQL/MariaDB)
-- Importe pelo phpMyAdmin (aba Importar ou SQL).
-- ATENÇÃO: apaga e recria o banco secretaria_digital.
--
-- Credencial do primeiro acesso:
--   login: admin.fatec    senha: Fatec@2026
-- Senha gravada com SHA-256 e salt baseado no login:
--   SHA2(CONCAT(login, senha), 256)
--
-- O conteúdo (cursos, tipos de requerimento, FAQ, respostas
-- prontas, etapas do estágio e avisos do mural) foi cadastrado
-- pelas telas do sistema e exportado junto com a estrutura.
-- =========================================================

DROP DATABASE IF EXISTS secretaria_digital;
CREATE DATABASE secretaria_digital
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;
USE secretaria_digital;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ---------------------------------------------------------
-- Estrutura das 19 tabelas
-- ---------------------------------------------------------
/*M!999999\- enable the sandbox mode */ 

CREATE TABLE `tb_anexos` (
  `id_anexo` int(11) NOT NULL AUTO_INCREMENT,
  `id_chamado` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `nome_original` varchar(255) NOT NULL,
  `arquivo` varchar(255) NOT NULL,
  `tamanho` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_anexo`),
  KEY `fk_anexos_chamado` (`id_chamado`),
  KEY `fk_anexos_usuario` (`id_usuario`),
  CONSTRAINT `fk_anexos_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  CONSTRAINT `fk_anexos_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_auditoria` (
  `id_auditoria` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` int(11) DEFAULT NULL,
  `acao` varchar(60) NOT NULL,
  `tabela` varchar(60) DEFAULT NULL,
  `id_registro` int(11) DEFAULT NULL,
  `detalhes` varchar(255) DEFAULT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_auditoria`),
  KEY `idx_auditoria_data` (`criado_em`),
  KEY `fk_auditoria_usuario` (`id_usuario`),
  CONSTRAINT `fk_auditoria_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_avisos` (
  `id_aviso` int(11) NOT NULL AUTO_INCREMENT,
  `titulo` varchar(150) NOT NULL,
  `texto` text NOT NULL,
  `imagem` varchar(255) DEFAULT NULL,
  `publicado` tinyint(1) NOT NULL DEFAULT 1,
  `exibir_ate` date DEFAULT NULL,
  `id_autor` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_aviso`),
  KEY `fk_avisos_autor` (`id_autor`),
  CONSTRAINT `fk_avisos_autor` FOREIGN KEY (`id_autor`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_chamados` (
  `id_chamado` int(11) NOT NULL AUTO_INCREMENT,
  `id_aluno` int(11) NOT NULL,
  `id_tipo` int(11) NOT NULL,
  `id_responsavel` int(11) DEFAULT NULL,
  `assunto` varchar(150) NOT NULL,
  `descricao` text NOT NULL,
  `status` enum('aberto','em_analise','aguardando_aluno','aguardando_coordenacao','deferido','indeferido','concluido') NOT NULL DEFAULT 'aberto',
  `prazo` date NOT NULL,
  `parecer` text DEFAULT NULL,
  `id_parecerista` int(11) DEFAULT NULL,
  `parecer_em` datetime DEFAULT NULL,
  `aguardando_desde` datetime DEFAULT NULL,
  `ultimo_lembrete` datetime DEFAULT NULL,
  `avaliacao` tinyint(4) DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_chamado`),
  KEY `idx_chamados_status` (`status`),
  KEY `idx_chamados_prazo` (`prazo`),
  KEY `fk_chamados_aluno` (`id_aluno`),
  KEY `fk_chamados_tipo` (`id_tipo`),
  KEY `fk_chamados_responsavel` (`id_responsavel`),
  KEY `fk_chamados_parecerista` (`id_parecerista`),
  CONSTRAINT `fk_chamados_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `tb_usuarios` (`id_usuario`),
  CONSTRAINT `fk_chamados_parecerista` FOREIGN KEY (`id_parecerista`) REFERENCES `tb_usuarios` (`id_usuario`),
  CONSTRAINT `fk_chamados_responsavel` FOREIGN KEY (`id_responsavel`) REFERENCES `tb_usuarios` (`id_usuario`),
  CONSTRAINT `fk_chamados_tipo` FOREIGN KEY (`id_tipo`) REFERENCES `tb_tipos` (`id_tipo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_chat` (
  `id_chat` int(11) NOT NULL AUTO_INCREMENT,
  `id_remetente` int(11) NOT NULL,
  `id_destinatario` int(11) DEFAULT NULL,
  `mensagem` varchar(1000) NOT NULL,
  `lida` tinyint(1) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_chat`),
  KEY `idx_chat_conversa` (`id_destinatario`,`id_remetente`),
  KEY `fk_chat_remetente` (`id_remetente`),
  CONSTRAINT `fk_chat_destinatario` FOREIGN KEY (`id_destinatario`) REFERENCES `tb_usuarios` (`id_usuario`),
  CONSTRAINT `fk_chat_remetente` FOREIGN KEY (`id_remetente`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_chat_geral_lido` (
  `id_usuario` int(11) NOT NULL,
  `ultimo_id` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_usuario`),
  CONSTRAINT `fk_chatlido_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_configuracoes` (
  `chave` varchar(60) NOT NULL,
  `valor` text DEFAULT NULL,
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`chave`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_cursos` (
  `id_curso` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `sigla` varchar(10) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_curso`),
  UNIQUE KEY `uk_cursos_sigla` (`sigla`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_documentos` (
  `id_documento` int(11) NOT NULL AUTO_INCREMENT,
  `codigo` char(16) NOT NULL,
  `id_aluno` int(11) NOT NULL,
  `tipo` enum('matricula','frequencia') NOT NULL,
  `emitido_em` datetime NOT NULL DEFAULT current_timestamp(),
  `valido_ate` date NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_documento`),
  UNIQUE KEY `uk_documentos_codigo` (`codigo`),
  KEY `fk_documentos_aluno` (`id_aluno`),
  CONSTRAINT `fk_documentos_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_entregas` (
  `id_entrega` int(11) NOT NULL AUTO_INCREMENT,
  `id_estagio` int(11) NOT NULL,
  `id_etapa` int(11) NOT NULL,
  `arquivo` varchar(255) NOT NULL,
  `nome_original` varchar(255) NOT NULL,
  `tamanho` int(11) NOT NULL,
  `status` enum('enviado','aprovado','correcao') NOT NULL DEFAULT 'enviado',
  `observacao` varchar(500) DEFAULT NULL,
  `id_avaliador` int(11) DEFAULT NULL,
  `avaliado_em` datetime DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_entrega`),
  KEY `idx_entregas_status` (`status`),
  KEY `fk_entregas_estagio` (`id_estagio`),
  KEY `fk_entregas_etapa` (`id_etapa`),
  KEY `fk_entregas_avaliador` (`id_avaliador`),
  CONSTRAINT `fk_entregas_avaliador` FOREIGN KEY (`id_avaliador`) REFERENCES `tb_usuarios` (`id_usuario`),
  CONSTRAINT `fk_entregas_estagio` FOREIGN KEY (`id_estagio`) REFERENCES `tb_estagios` (`id_estagio`) ON DELETE CASCADE,
  CONSTRAINT `fk_entregas_etapa` FOREIGN KEY (`id_etapa`) REFERENCES `tb_etapas` (`id_etapa`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_estagios` (
  `id_estagio` int(11) NOT NULL AUTO_INCREMENT,
  `id_aluno` int(11) NOT NULL,
  `empresa` varchar(150) NOT NULL,
  `cnpj` varchar(20) DEFAULT NULL,
  `supervisor` varchar(120) NOT NULL,
  `email_supervisor` varchar(120) DEFAULT NULL,
  `area` varchar(120) DEFAULT NULL,
  `horas_semana` tinyint(4) NOT NULL,
  `data_inicio` date NOT NULL,
  `data_fim` date NOT NULL,
  `situacao` enum('em_andamento','concluido','cancelado') NOT NULL DEFAULT 'em_andamento',
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_estagio`),
  KEY `fk_estagios_aluno` (`id_aluno`),
  CONSTRAINT `fk_estagios_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_etapas` (
  `id_etapa` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `descricao` text DEFAULT NULL,
  `ordem` smallint(6) NOT NULL DEFAULT 1,
  `prazo_dias` smallint(6) DEFAULT NULL,
  `obrigatoria` tinyint(1) NOT NULL DEFAULT 1,
  `modelo` varchar(255) DEFAULT NULL,
  `modelo_nome` varchar(255) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_etapa`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_faq` (
  `id_faq` int(11) NOT NULL AUTO_INCREMENT,
  `pergunta` varchar(255) NOT NULL,
  `resposta` text NOT NULL,
  `categoria` varchar(60) DEFAULT NULL,
  `palavras_chave` varchar(255) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `id_autor` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_faq`),
  KEY `fk_faq_autor` (`id_autor`),
  CONSTRAINT `fk_faq_autor` FOREIGN KEY (`id_autor`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_historico` (
  `id_historico` int(11) NOT NULL AUTO_INCREMENT,
  `id_chamado` int(11) NOT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `acao` varchar(100) NOT NULL,
  `status_anterior` varchar(30) DEFAULT NULL,
  `status_novo` varchar(30) DEFAULT NULL,
  `observacao` varchar(255) DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_historico`),
  KEY `fk_historico_chamado` (`id_chamado`),
  KEY `fk_historico_usuario` (`id_usuario`),
  CONSTRAINT `fk_historico_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  CONSTRAINT `fk_historico_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_mensagens` (
  `id_mensagem` int(11) NOT NULL AUTO_INCREMENT,
  `id_chamado` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `mensagem` text NOT NULL,
  `interna` tinyint(1) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_mensagem`),
  KEY `fk_mensagens_chamado` (`id_chamado`),
  KEY `fk_mensagens_usuario` (`id_usuario`),
  CONSTRAINT `fk_mensagens_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  CONSTRAINT `fk_mensagens_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_notificacoes` (
  `id_notificacao` int(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` int(11) NOT NULL,
  `id_chamado` int(11) DEFAULT NULL,
  `canal` enum('sistema','email','whatsapp') NOT NULL DEFAULT 'sistema',
  `mensagem` varchar(255) NOT NULL,
  `lida` tinyint(1) NOT NULL DEFAULT 0,
  `enviada` tinyint(1) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_notificacao`),
  KEY `fk_notificacoes_usuario` (`id_usuario`),
  KEY `fk_notificacoes_chamado` (`id_chamado`),
  CONSTRAINT `fk_notificacoes_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  CONSTRAINT `fk_notificacoes_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_respostas` (
  `id_resposta` int(11) NOT NULL AUTO_INCREMENT,
  `titulo` varchar(100) NOT NULL,
  `texto` text NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `id_autor` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_resposta`),
  KEY `fk_respostas_autor` (`id_autor`),
  CONSTRAINT `fk_respostas_autor` FOREIGN KEY (`id_autor`) REFERENCES `tb_usuarios` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_tipos` (
  `id_tipo` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `descricao` text DEFAULT NULL,
  `documentos_exigidos` varchar(255) DEFAULT NULL,
  `prazo_dias` smallint(6) NOT NULL DEFAULT 5,
  `precisa_coordenacao` tinyint(1) NOT NULL DEFAULT 0,
  `exige_anexo` tinyint(1) NOT NULL DEFAULT 0,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_tipo`),
  UNIQUE KEY `uk_tipos_nome` (`nome`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `tb_usuarios` (
  `id_usuario` int(11) NOT NULL AUTO_INCREMENT,
  `nome` varchar(120) NOT NULL,
  `login` varchar(50) NOT NULL,
  `senha` char(64) NOT NULL,
  `email` varchar(120) NOT NULL,
  `nivel` enum('aluno','secretaria','coordenacao','admin') NOT NULL,
  `id_curso` int(11) DEFAULT NULL,
  `ra` varchar(20) DEFAULT NULL,
  `semestre` tinyint(4) DEFAULT NULL,
  `telefone` varchar(20) NOT NULL,
  `aviso_whatsapp` tinyint(1) NOT NULL DEFAULT 0,
  `aviso_email` tinyint(1) NOT NULL DEFAULT 1,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `uk_usuarios_login` (`login`),
  UNIQUE KEY `uk_usuarios_email` (`email`),
  UNIQUE KEY `uk_usuarios_ra` (`ra`),
  KEY `fk_usuarios_curso` (`id_curso`),
  CONSTRAINT `fk_usuarios_curso` FOREIGN KEY (`id_curso`) REFERENCES `tb_cursos` (`id_curso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- ---------------------------------------------------------
-- Usuário administrador do primeiro acesso
-- ---------------------------------------------------------
INSERT INTO tb_usuarios (nome, login, senha, email, nivel, telefone)
VALUES ('Administrador do Sistema', 'admin.fatec', SHA2(CONCAT('admin.fatec', 'Fatec@2026'), 256), 'admin.fatec@secretariadigital.local', 'admin', '');

-- ---------------------------------------------------------
-- Conteúdo cadastrado pelas telas do sistema
-- ---------------------------------------------------------
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (1,'Análise e Desenvolvimento de Sistemas','ADS',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (2,'Administração','ADM',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (3,'Gestão Empresarial','GE',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (4,'Gestão Comercial','GC',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (5,'Gestão da Produção Industrial','GPI',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (6,'Segurança da Informação','SI',1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (1,'Revisão de nota','Revisão da média final. O pedido oficial é feito no sistema acadêmico em até 3 dias da divulgação.','Avaliação ou comprovante, se houver',3,1,0,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (2,'Aproveitamento de estudos','Dispensa de disciplina já cursada com aprovação em outra instituição de ensino superior.','Histórico escolar, ementas e plano de ensino (últimos 10 anos)',15,1,1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (3,'Trancamento de matrícula','Pausa do curso por um período letivo, pedida até 2/3 do período.','Comprovantes, nos casos excepcionais',10,1,0,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (4,'Abono de faltas','Abono nas situações previstas no regulamento. Entregar em até 5 dias corridos do fato.','Atestado ou comprovante da situação',5,1,1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (5,'Regime de exercícios domiciliares','Atividades em casa em caso de incapacidade física temporária. Pedir em até 5 dias do início do afastamento.','Atestado médico com período de afastamento (em regra, 10 dias ou mais)',5,1,1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (6,'Ajuste de matrícula','Ajustes de rematrícula nos prazos do calendário acadêmico.','Comprovante do motivo, se houver',5,0,0,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (7,'Desistência de disciplina','Desistência até metade da carga horária, apenas na primeira matrícula na disciplina.','Não há',5,0,0,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (8,'Cancelamento de matrícula','Encerramento do vínculo a pedido do aluno.','Documento de identificação',10,0,0,1,'2026-11-30 20:26:01');
INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES (9,'Equivalência de estágio','Uso de experiência profissional na área como estágio obrigatório.','Carta de vínculo ou comprovantes, relatório final e ficha de equivalência',15,1,1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (1,'Como tiro uma declaração?','Entre no sistema, abra Declarações no menu e escolha matrícula ou frequência. A declaração sai na hora, com código e QR Code para validação.','Sistema','declaração, matrícula, frequência',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (2,'Como acompanho uma solicitação?','Acesse seus chamados no sistema para consultar o status e as mensagens da secretaria.','Sistema','chamado, solicitação, status, acompanhamento',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (3,'Onde consulto prazos e calendário acadêmico?','Consulte o calendário acadêmico e os comunicados oficiais da unidade. Em caso de dúvida, entre em contato com a secretaria.','Informações acadêmicas','prazo, calendário, secretaria',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (4,'Como solicito aproveitamento de estudos?','O ingressante deve pedir no sistema acadêmico em até 7 dias corridos do início das aulas. Documentos entregues do 8º ao 45º dia valem só para disciplinas do 2º semestre em diante. Anexe histórico, ementas e planos de ensino. É preciso ter conteúdo semelhante e pelo menos 70% da carga horária.','Matrícula','aproveitamento, dispensa, ementa, histórico',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (5,'Como faço a rematrícula?','A rematrícula é obrigatória em todo período, é responsabilidade do aluno e é feita pelo sistema acadêmico, nas datas do calendário. Quem não faz a rematrícula pode ter a matrícula cancelada.','Matrícula','rematrícula, renovar matrícula, semestre',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (6,'Como funciona o trancamento de matrícula?','Em cursos semestrais são permitidos 2 trancamentos, seguidos ou não. O pedido vai do primeiro dia letivo até 2/3 do período. No primeiro semestre só é concedido por incapacidade comprovada ou serviço militar.','Matrícula','trancamento, trancar, pausar curso',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (7,'Posso desistir de apenas uma disciplina?','Sim, até metade da carga horária da disciplina e somente na primeira vez em que você se matricula nela. Desistir de todas equivale a trancar o curso.','Matrícula','desistência, disciplina',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (8,'Qual é a frequência mínima?','A frequência mínima é de 75% nas atividades presenciais. Quem falta mais de 25% das aulas é reprovado na disciplina, mesmo com nota suficiente.','Frequência','faltas, presença, 75%',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (9,'Quando tenho direito a abono de faltas?','Exemplos: atestado médico ou odontológico (até 5 dias no período), serviço militar, convocação judicial, licença-paternidade, falecimento de familiares, congressos e competições oficiais. Entregue o comprovante à secretaria em até 5 dias corridos.','Frequência','abono, atestado, falta, luto',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (10,'Fiquei doente por muitos dias. O que faço?','Peça o regime de exercícios domiciliares em até 5 dias corridos do início do afastamento. Em regra, o atestado deve cobrir pelo menos 10 dias. O pedido depende de aprovação da coordenação e não vale para atividades práticas, como estágio e laboratório.','Frequência','atestado, exercício domiciliar, afastamento',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (11,'Posso pedir revisão da média?','Sim, se você achar que houve engano. Faça o pedido no sistema acadêmico em até 3 dias corridos após a divulgação da média. O professor tem o mesmo prazo para revisar.','Avaliações','revisão, nota, média',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (12,'Quando posso fazer o estágio obrigatório?','O estágio obrigatório tem 240 horas. Começa a partir do 3º semestre em ADS e Gestão Empresarial, e do 4º em Gestão Comercial e Segurança da Informação. É preciso estar com a matrícula ativa.','Estágio','estágio, obrigatório, 240 horas',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (13,'Quais documentos entrego antes de começar o estágio?','Termo de Compromisso de Estágio, Plano de Atividades e cópia da apólice de seguro contra acidentes pessoais. A Fatec assina por último; aguarde 3 dias úteis.','Estágio','estágio, termo de compromisso, plano de atividades, documento',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (14,'Quando entrego os relatórios de estágio?','O relatório parcial é exigido quando o termo vale por mais de 6 meses. Ao completar 240 horas do estágio obrigatório, entregue o relatório final e a ficha de avaliação de desempenho.','Estágio','estágio, relatório, avaliação',1,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (1,'Solicitação recebida','Sua solicitação foi recebida pela secretaria. Acompanhe as atualizações e eventuais pedidos de informação pelo sistema.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (2,'Documento pendente','Para dar continuidade à solicitação, envie os documentos indicados na mensagem do chamado.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (3,'Consulte o calendário acadêmico','Os prazos dependem do calendário e dos procedimentos acadêmicos vigentes. Consulte os comunicados oficiais ou procure a secretaria.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (4,'Documento ilegível','O arquivo enviado está ilegível ou incompleto. Envie novamente, em PDF, PNG ou JPG de até 2 MB, com todas as páginas visíveis.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (5,'Encaminhado à coordenação','Conferimos sua documentação e encaminhamos o pedido para o parecer da coordenação do curso. Acompanhe pelo sistema.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (6,'Em análise','Sua solicitação está em análise pela secretaria. Avisaremos pelo sistema quando houver atualização.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (7,'Atestado fora do prazo','O comprovante deve ser entregue em até 5 dias corridos do fato. Informe neste chamado a data do ocorrido para conferência.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (8,'Faltam ementas','Para analisar o aproveitamento, envie o histórico escolar, as ementas e os planos de ensino das disciplinas cursadas.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (9,'Declaração pelo sistema','Você pode emitir sua declaração de matrícula ou de frequência na hora, na área de Declarações do sistema.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES (10,'Solicitação concluída','Sua solicitação foi concluída. Se puder, avalie o atendimento. Para um novo assunto, abra outro chamado.',1,1,'2026-11-30 20:26:01');
INSERT INTO `tb_etapas` (`id_etapa`, `nome`, `descricao`, `ordem`, `prazo_dias`, `obrigatoria`, `modelo`, `modelo_nome`, `ativo`, `criado_em`) VALUES (1,'Termo de Compromisso de Estágio','Antes de começar, preencha a versão correta do termo (as outras estão no site da Fatec). Colete as assinaturas em 3 vias e envie em PDF.',1,0,1,NULL,NULL,1,'2026-11-30 20:26:01');
INSERT INTO `tb_etapas` (`id_etapa`, `nome`, `descricao`, `ordem`, `prazo_dias`, `obrigatoria`, `modelo`, `modelo_nome`, `ativo`, `criado_em`) VALUES (2,'Plano de Atividades de Estágio','Descreva com o supervisor as atividades previstas. Assine e envie em PDF antes do início.',2,0,1,NULL,NULL,1,'2026-11-30 20:26:01');
INSERT INTO `tb_etapas` (`id_etapa`, `nome`, `descricao`, `ordem`, `prazo_dias`, `obrigatoria`, `modelo`, `modelo_nome`, `ativo`, `criado_em`) VALUES (3,'Apólice de seguro contra acidentes pessoais','Envie a cópia da apólice, mesmo que o número já esteja no termo.',3,0,1,NULL,NULL,1,'2026-11-30 20:26:01');
INSERT INTO `tb_etapas` (`id_etapa`, `nome`, `descricao`, `ordem`, `prazo_dias`, `obrigatoria`, `modelo`, `modelo_nome`, `ativo`, `criado_em`) VALUES (4,'Relatório parcial de estágio','Obrigatório se o termo valer por mais de 6 meses. Preencha, assine e envie em PDF.',4,180,0,NULL,NULL,1,'2026-11-30 20:26:01');
INSERT INTO `tb_etapas` (`id_etapa`, `nome`, `descricao`, `ordem`, `prazo_dias`, `obrigatoria`, `modelo`, `modelo_nome`, `ativo`, `criado_em`) VALUES (5,'Relatório final de estágio supervisionado','Entregue após completar 240 horas. Assine e envie em PDF.',5,NULL,1,NULL,NULL,1,'2026-11-30 20:26:01');
INSERT INTO `tb_etapas` (`id_etapa`, `nome`, `descricao`, `ordem`, `prazo_dias`, `obrigatoria`, `modelo`, `modelo_nome`, `ativo`, `criado_em`) VALUES (6,'Ficha de avaliação de desempenho do estagiário','Preenchida pelo supervisor após as 240 horas. Envie assinada em PDF.',6,NULL,1,NULL,NULL,1,'2026-11-30 20:26:01');
INSERT INTO `tb_avisos` (`id_aviso`, `titulo`, `texto`, `imagem`, `publicado`, `exibir_ate`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (1,'Consulte os comunicados acadêmicos','Acompanhe os comunicados oficiais e o calendário acadêmico para verificar prazos, atividades e orientações da unidade.','',1,NULL,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_avisos` (`id_aviso`, `titulo`, `texto`, `imagem`, `publicado`, `exibir_ate`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (2,'Atenção à rematrícula','A rematrícula é obrigatória e feita pelo sistema acadêmico. Confira as datas no calendário.','20261130232601_5546.png',1,NULL,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_avisos` (`id_aviso`, `titulo`, `texto`, `imagem`, `publicado`, `exibir_ate`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (3,'Declarações na hora','Emita declarações de matrícula e frequência, com validação por QR Code.','20261130232601_1223.png',1,NULL,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_avisos` (`id_aviso`, `titulo`, `texto`, `imagem`, `publicado`, `exibir_ate`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (4,'Documentos de estágio','Consulte o Guia do estágio, baixe os modelos e envie cada documento pelo sistema.','20261130232601_4488.png',1,NULL,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');
INSERT INTO `tb_avisos` (`id_aviso`, `titulo`, `texto`, `imagem`, `publicado`, `exibir_ate`, `id_autor`, `criado_em`, `atualizado_em`) VALUES (5,'Conheça a Secretaria Digital','Abra requerimentos, anexe documentos e acompanhe cada etapa pelo sistema.','20261130232601_5355.png',1,NULL,1,'2026-11-30 20:26:01','2026-11-30 20:26:01');

SET FOREIGN_KEY_CHECKS = 1;
