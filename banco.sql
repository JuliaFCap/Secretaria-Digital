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
-- prontas, etapas do estágio, avisos do mural, usuários de teste
-- chamados de exemplo e um estágio de exemplo) foi cadastrado
-- pelas telas do sistema
-- e exportado junto com a estrutura.
--
-- Usuários de teste (senha de todos: Teste@123):
--   secretaria: sofia.martins, carla.souza
--   coordenação ADS: renata.almeida   aluno ADS: mario.ambrosio
--   (lista completa no README)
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
-- Dados cadastrados pelas telas do sistema
-- ---------------------------------------------------------
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (1,'Análise e Desenvolvimento de Sistemas','ADS',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (2,'Administração','ADM',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (3,'Gestão Empresarial','GE',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (4,'Gestão Comercial','GC',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (5,'Gestão da Produção Industrial','GPI',1,'2026-11-30 20:26:01');
INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES (6,'Segurança da Informação','SI',1,'2026-11-30 20:26:01');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (1,'Administrador do Sistema','admin.fatec','971ce4f883270b6a401ca239b914d5b7a115ca207da6106f554b6e63b36f9064','admin.fatec@secretariadigital.local','admin',NULL,NULL,NULL,'',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (2,'Samanta Santos','samanta.santos','3d244bd9a726bce7f291007708e26b4701eddb9e7666ff13b26c0a387ba7b581','samanta.santos@secretariadigital.local','admin',NULL,NULL,NULL,'',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (3,'Sofia Martins','sofia.martins','eafe8a57f17e64eac348517b31f7900c270ba0093daca4e72f5a7c9a4bf7c86f','sofia.martins@secretariadigital.local','secretaria',NULL,NULL,NULL,'(16) 99701-1000',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (4,'Carla Souza','carla.souza','62d0ad325d0020391a3151fe9b1251eb366cc786278647e95c8bb387022df41a','carla.souza@secretariadigital.local','secretaria',NULL,NULL,NULL,'(16) 99701-1001',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (5,'Renata Almeida','renata.almeida','76b31307c5ac03e17947e7655693e941efaaa19f932b9f5a2208df81e1de65fa','renata.almeida@secretariadigital.local','coordenacao',1,NULL,NULL,'',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (6,'Marcos Ribeiro','marcos.ribeiro','71e740c174ad589409a6ab365977aac3cbeb3a21d286cfb30d07b35c0dc3cb60','marcos.ribeiro@secretariadigital.local','coordenacao',2,NULL,NULL,'',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (7,'Helena Duarte','helena.duarte','469c5fd02f68956a72e56ea4438633a735e6dffb58d8c1cc953d1c87c5bfcde2','helena.duarte@secretariadigital.local','coordenacao',3,NULL,NULL,'',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (8,'Caio Nogueira','caio.nogueira','a7fac7be35924568a1ae28813df31cfde355a0b22e7666af17387aacb44ddbed','caio.nogueira@secretariadigital.local','coordenacao',4,NULL,NULL,'',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (9,'Lívia Monteiro','livia.monteiro','b2004cc7fb534a3684aa655cdaa535f85093aabcb4bdc771aaf6e31e1612d733','livia.monteiro@secretariadigital.local','coordenacao',5,NULL,NULL,'',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (10,'Mário Ambrósio','mario.ambrosio','ed93ab89a4b77c37d5f85eed480bed1981fd3bc5ed5e52d15e92355bd319c41f','mario.ambrosio@secretariadigital.local','aluno',1,'20250001',3,'(16) 99702-0001',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (11,'Lara Mendonça','lara.mendonca','bfe84076fef370614b871debe8064048f1cc9370096981f25cc7eba1a83559ef','lara.mendonca@secretariadigital.local','aluno',1,'20250002',2,'(16) 99702-0002',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (12,'Pedro Azevedo','pedro.azevedo','dab9f6959bdff8e98676ce8eb1d77993ed2394ab91471d372b24f5a65594b200','pedro.azevedo@secretariadigital.local','aluno',2,'20250003',4,'(16) 99702-0003',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (13,'Camila Tavares','camila.tavares','3a1acf948f3e01f9f3bfd9a094fe7f171c6f14654f9babefefbf97c4550972ee','camila.tavares@secretariadigital.local','aluno',3,'20250004',3,'(16) 99702-0004',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (14,'Rafael Campos','rafael.campos','db6c3ddee6bc41f02f49a99fcb69235861bcc8bc88b47c20dcf6e338c71cf2ae','rafael.campos@secretariadigital.local','aluno',4,'20250005',5,'(16) 99702-0005',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (15,'Isabela Freire','isabela.freire','586858b72731e604a106df58b61e78327065781f3d3dec1e2677899af1d4d496','isabela.freire@secretariadigital.local','aluno',5,'20250006',6,'(16) 99702-0006',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (16,'Diego Barros','diego.barros','a7117f4dd2b255bdc0cd9bb1ffb2f69994c4df9ee848767c13e5d0d143737cbe','diego.barros@secretariadigital.local','aluno',6,'20250007',1,'(16) 99702-0007',0,1,1,'2026-11-30 21:48:39');
INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES (17,'Bruno Alves','bruno.alves','477219c0b0fbb4386aa52a3141d29f07fd0b4c166dcff0d976a3e9ad77381a81','bruno.alves@secretariadigital.local','aluno',1,'20260001',3,'(16) 99701-2002',0,1,1,'2026-11-30 21:48:39');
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
INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES (1,10,6,NULL,'Incluir Engenharia de Software III','A disciplina não apareceu na minha rematrícula do 3º semestre.','aberto','2026-12-05',NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-30 21:48:39','2026-11-30 21:48:39');
INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES (2,11,7,3,'Desistência de Cálculo','Gostaria de desistir de Cálculo neste semestre; é minha primeira matrícula na disciplina.','em_analise','2026-12-05',NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-30 21:48:39','2026-11-30 21:48:39');
INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES (3,10,3,3,'Trancamento do próximo semestre','Preciso trancar a matrícula por motivo de trabalho.','aguardando_aluno','2026-12-10',NULL,NULL,NULL,'2026-11-30 21:48:39',NULL,NULL,'2026-11-30 21:48:39','2026-11-30 21:48:39');
INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES (4,10,1,3,'Revisão da média de Banco de Dados','Acredito que houve engano no lançamento da P2.','aguardando_coordenacao','2026-12-03',NULL,NULL,NULL,NULL,NULL,NULL,'2026-11-30 21:48:39','2026-11-30 21:48:39');
INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES (5,11,1,3,'Revisão da média de Algoritmos','A média publicada não considera o trabalho entregue.','deferido','2026-12-03','Trabalho localizado e incluído no cálculo. A média será corrigida.',5,'2026-11-30 21:48:39',NULL,NULL,NULL,'2026-11-30 21:48:39','2026-11-30 21:48:39');
INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES (6,13,3,3,'Trancamento no 1º mês','Gostaria de trancar a matrícula deste semestre.','indeferido','2026-12-10','O pedido foi feito após 2/3 do período letivo, fora do prazo do regulamento.',7,'2026-11-30 21:48:39',NULL,NULL,NULL,'2026-11-30 21:48:39','2026-11-30 21:48:39');
INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES (7,12,8,3,'Cancelamento de matrícula','Fui aprovado em outra instituição e quero encerrar o vínculo.','concluido','2026-12-10',NULL,NULL,NULL,NULL,NULL,5,'2026-11-30 21:48:39','2026-11-30 21:48:39');
INSERT INTO `tb_mensagens` (`id_mensagem`, `id_chamado`, `id_usuario`, `mensagem`, `interna`, `criado_em`) VALUES (1,2,3,'Recebemos seu pedido e estamos conferindo a carga horária já cursada.',0,'2026-11-30 21:48:39');
INSERT INTO `tb_mensagens` (`id_mensagem`, `id_chamado`, `id_usuario`, `mensagem`, `interna`, `criado_em`) VALUES (2,3,3,'Para analisar, envie a declaração da empresa com o seu horário de trabalho.',0,'2026-11-30 21:48:39');
INSERT INTO `tb_mensagens` (`id_mensagem`, `id_chamado`, `id_usuario`, `mensagem`, `interna`, `criado_em`) VALUES (3,4,3,'Conferimos seu pedido e encaminhamos para o parecer da coordenação do curso. Acompanhe pelo sistema.',0,'2026-11-30 21:48:39');
INSERT INTO `tb_mensagens` (`id_mensagem`, `id_chamado`, `id_usuario`, `mensagem`, `interna`, `criado_em`) VALUES (4,4,3,'Professor confirmou divergência entre o diário e a prova.',1,'2026-11-30 21:48:39');
INSERT INTO `tb_mensagens` (`id_mensagem`, `id_chamado`, `id_usuario`, `mensagem`, `interna`, `criado_em`) VALUES (5,7,3,'Matrícula cancelada conforme solicitado. Boa sorte na nova instituição!',0,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (1,1,10,'Chamado aberto pelo aluno',NULL,'aberto',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (2,2,11,'Chamado aberto pelo aluno',NULL,'aberto',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (3,2,3,'Assumiu o chamado',NULL,NULL,NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (4,2,3,'Status alterado','aberto','em_analise',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (5,3,10,'Chamado aberto pelo aluno',NULL,'aberto',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (6,3,3,'Assumiu o chamado',NULL,NULL,NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (7,3,3,'Status alterado','aberto','em_analise',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (8,3,3,'Status alterado','em_analise','aguardando_aluno','Pedido de documento','2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (9,4,10,'Chamado aberto pelo aluno',NULL,'aberto',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (10,4,3,'Assumiu o chamado',NULL,NULL,NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (11,4,3,'Status alterado','aberto','em_analise',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (12,4,3,'Status alterado','em_analise','aguardando_coordenacao','Encaminhado à coordenação','2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (13,5,11,'Chamado aberto pelo aluno',NULL,'aberto',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (14,5,3,'Assumiu o chamado',NULL,NULL,NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (15,5,3,'Status alterado','aberto','em_analise',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (16,5,3,'Status alterado','em_analise','aguardando_coordenacao',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (17,5,5,'Status alterado','aguardando_coordenacao','deferido','Parecer da coordenação','2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (18,6,13,'Chamado aberto pelo aluno',NULL,'aberto',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (19,6,3,'Assumiu o chamado',NULL,NULL,NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (20,6,3,'Status alterado','aberto','em_analise',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (21,6,3,'Status alterado','em_analise','aguardando_coordenacao',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (22,6,7,'Status alterado','aguardando_coordenacao','indeferido','Parecer da coordenação','2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (23,7,12,'Chamado aberto pelo aluno',NULL,'aberto',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (24,7,3,'Assumiu o chamado',NULL,NULL,NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (25,7,3,'Status alterado','aberto','em_analise',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (26,7,3,'Status alterado','em_analise','concluido',NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES (27,7,12,'Aluno avaliou o atendimento com nota 5',NULL,NULL,NULL,'2026-11-30 21:48:39');
INSERT INTO `tb_documentos` (`id_documento`, `codigo`, `id_aluno`, `tipo`, `emitido_em`, `valido_ate`, `ativo`) VALUES (1,'EE7914A71B760AC9',10,'matricula','2026-11-30 21:48:39','2027-02-28',1);
INSERT INTO `tb_documentos` (`id_documento`, `codigo`, `id_aluno`, `tipo`, `emitido_em`, `valido_ate`, `ativo`) VALUES (2,'219EB7C290DCAEC7',11,'frequencia','2026-11-30 21:48:39','2027-02-28',1);
INSERT INTO `tb_estagios` (`id_estagio`, `id_aluno`, `empresa`, `cnpj`, `supervisor`, `email_supervisor`, `area`, `horas_semana`, `data_inicio`, `data_fim`, `situacao`, `criado_em`) VALUES (1,10,'Embraer','07.689.002/0001-89','Arnaldo Silva Silveira','arnaldo.silva@gmail.com','Desenvolvimento de Software',30,'2026-12-01','2027-12-01','em_andamento','2026-12-01 13:59:09');
INSERT INTO `tb_entregas` (`id_entrega`, `id_estagio`, `id_etapa`, `arquivo`, `nome_original`, `tamanho`, `status`, `observacao`, `id_avaliador`, `avaliado_em`, `criado_em`) VALUES (1,1,1,'20261201165910_679b7d3f6a2d.pdf','Termo_de_Compromisso_Mario.pdf',2062,'aprovado',NULL,5,'2026-12-01 13:59:13','2026-12-01 13:59:10');
INSERT INTO `tb_entregas` (`id_entrega`, `id_estagio`, `id_etapa`, `arquivo`, `nome_original`, `tamanho`, `status`, `observacao`, `id_avaliador`, `avaliado_em`, `criado_em`) VALUES (2,1,2,'20261201165910_6200d075f216.pdf','Plano_de_Atividades_Mario.pdf',2153,'aprovado',NULL,5,'2026-12-01 13:59:14','2026-12-01 13:59:10');
INSERT INTO `tb_entregas` (`id_entrega`, `id_estagio`, `id_etapa`, `arquivo`, `nome_original`, `tamanho`, `status`, `observacao`, `id_avaliador`, `avaliado_em`, `criado_em`) VALUES (3,1,3,'20261201165911_0f7f5c4a663a.pdf','Apolice_de_Seguro_Mario.pdf',2108,'enviado',NULL,NULL,NULL,'2026-12-01 13:59:11');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (1,10,1,'sistema','Recebemos sua solicitação. O número do chamado é #1.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (2,3,1,'sistema','Novo chamado #1 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (3,4,1,'sistema','Novo chamado #1 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (4,11,2,'sistema','Recebemos sua solicitação. O número do chamado é #2.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (5,3,2,'sistema','Novo chamado #2 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (6,4,2,'sistema','Novo chamado #2 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (7,11,2,'sistema','Seu chamado #2 agora está: Em análise.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (8,11,2,'sistema','Nova resposta no seu chamado #2.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (9,10,3,'sistema','Recebemos sua solicitação. O número do chamado é #3.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (10,3,3,'sistema','Novo chamado #3 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (11,4,3,'sistema','Novo chamado #3 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (12,10,3,'sistema','Seu chamado #3 agora está: Em análise.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (13,10,3,'sistema','Nova resposta no seu chamado #3.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (14,10,3,'sistema','Seu chamado #3 agora está: Aguardando aluno.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (15,10,4,'sistema','Recebemos sua solicitação. O número do chamado é #4.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (16,3,4,'sistema','Novo chamado #4 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (17,4,4,'sistema','Novo chamado #4 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (18,10,4,'sistema','Seu chamado #4 agora está: Em análise.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (19,10,4,'sistema','Nova resposta no seu chamado #4.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (20,10,4,'sistema','Seu chamado #4 agora está: Aguardando coordenação.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (21,5,4,'sistema','Chamado #4 aguarda o seu parecer.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (22,11,5,'sistema','Recebemos sua solicitação. O número do chamado é #5.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (23,3,5,'sistema','Novo chamado #5 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (24,4,5,'sistema','Novo chamado #5 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (25,11,5,'sistema','Seu chamado #5 agora está: Em análise.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (26,11,5,'sistema','Seu chamado #5 agora está: Aguardando coordenação.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (27,5,5,'sistema','Chamado #5 aguarda o seu parecer.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (28,11,5,'sistema','Seu chamado #5 agora está: Deferido.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (29,3,5,'sistema','A coordenação deu parecer no chamado #5: Deferido.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (30,13,6,'sistema','Recebemos sua solicitação. O número do chamado é #6.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (31,3,6,'sistema','Novo chamado #6 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (32,4,6,'sistema','Novo chamado #6 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (33,13,6,'sistema','Seu chamado #6 agora está: Em análise.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (34,13,6,'sistema','Seu chamado #6 agora está: Aguardando coordenação.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (35,7,6,'sistema','Chamado #6 aguarda o seu parecer.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (36,13,6,'sistema','Seu chamado #6 agora está: Indeferido.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (37,3,6,'sistema','A coordenação deu parecer no chamado #6: Indeferido.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (38,12,7,'sistema','Recebemos sua solicitação. O número do chamado é #7.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (39,3,7,'sistema','Novo chamado #7 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (40,4,7,'sistema','Novo chamado #7 na fila.',0,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (41,12,7,'sistema','Seu chamado #7 agora está: Em análise.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (42,12,7,'sistema','Nova resposta no seu chamado #7.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (43,12,7,'sistema','Seu chamado #7 agora está: Concluído.',1,0,'2026-11-30 21:48:39');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (44,5,NULL,'sistema','Mário Ambrósio enviou o documento \"Termo de Compromisso de Estágio\" do estágio #1.',1,0,'2026-12-01 13:59:10');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (45,5,NULL,'sistema','Mário Ambrósio enviou o documento \"Plano de Atividades de Estágio\" do estágio #1.',1,0,'2026-12-01 13:59:10');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (46,5,NULL,'sistema','Mário Ambrósio enviou o documento \"Apólice de seguro contra acidentes pessoais\" do estágio #1.',1,0,'2026-12-01 13:59:11');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (47,10,NULL,'sistema','Seu documento \"Termo de Compromisso de Estágio\" do estágio foi aprovado.',1,0,'2026-12-01 13:59:13');
INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES (48,10,NULL,'sistema','Seu documento \"Plano de Atividades de Estágio\" do estágio foi aprovado.',1,0,'2026-12-01 13:59:14');
INSERT INTO `tb_chat` (`id_chat`, `id_remetente`, `id_destinatario`, `mensagem`, `lida`, `criado_em`) VALUES (1,3,NULL,'Boa noite, equipe! Kanban em dia.',0,'2026-11-30 21:48:39');
INSERT INTO `tb_chat` (`id_chat`, `id_remetente`, `id_destinatario`, `mensagem`, `lida`, `criado_em`) VALUES (2,5,NULL,'Obrigada, Sofia. Parecer do #5 já registrado.',0,'2026-11-30 21:48:39');
INSERT INTO `tb_chat_geral_lido` (`id_usuario`, `ultimo_id`) VALUES (3,1);
INSERT INTO `tb_chat_geral_lido` (`id_usuario`, `ultimo_id`) VALUES (5,2);
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (1,1,'login','tb_usuarios',1,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (2,1,'cadastro','tb_usuarios',2,'Usuário samanta.santos (admin)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (3,1,'cadastro','tb_usuarios',3,'Usuário sofia.martins (secretaria)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (4,1,'cadastro','tb_usuarios',4,'Usuário carla.souza (secretaria)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (5,1,'cadastro','tb_usuarios',5,'Usuário renata.almeida (coordenacao)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (6,1,'cadastro','tb_usuarios',6,'Usuário marcos.ribeiro (coordenacao)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (7,1,'cadastro','tb_usuarios',7,'Usuário helena.duarte (coordenacao)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (8,1,'cadastro','tb_usuarios',8,'Usuário caio.nogueira (coordenacao)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (9,1,'cadastro','tb_usuarios',9,'Usuário livia.monteiro (coordenacao)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (10,1,'cadastro','tb_usuarios',10,'Usuário mario.ambrosio (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (11,1,'cadastro','tb_usuarios',11,'Usuário lara.mendonca (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (12,1,'cadastro','tb_usuarios',12,'Usuário pedro.azevedo (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (13,1,'cadastro','tb_usuarios',13,'Usuário camila.tavares (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (14,1,'cadastro','tb_usuarios',14,'Usuário rafael.campos (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (15,1,'cadastro','tb_usuarios',15,'Usuário isabela.freire (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (16,1,'cadastro','tb_usuarios',16,'Usuário diego.barros (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (17,1,'cadastro','tb_usuarios',17,'Usuário bruno.alves (aluno)','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (18,3,'login','tb_usuarios',3,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (19,5,'login','tb_usuarios',5,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (20,7,'login','tb_usuarios',7,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (21,10,'login','tb_usuarios',10,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (22,11,'login','tb_usuarios',11,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (23,10,'login','tb_usuarios',10,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (24,10,'login','tb_usuarios',10,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (25,11,'login','tb_usuarios',11,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (26,13,'login','tb_usuarios',13,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (27,12,'login','tb_usuarios',12,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (28,12,'login','tb_usuarios',12,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (29,10,'login','tb_usuarios',10,'Entrou no sistema','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (30,10,'emissao','tb_documentos',1,'Declaração de matricula, código EE7914A71B760AC9','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (31,3,'emissao','tb_documentos',2,'Declaração de frequencia, código 219EB7C290DCAEC7','127.0.0.1','2026-11-30 21:48:39');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (32,10,'login','tb_usuarios',10,'Entrou no sistema','127.0.0.1','2026-12-01 13:59:08');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (33,10,'cadastro','tb_estagios',1,'Estágio em Embraer','127.0.0.1','2026-12-01 13:59:09');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (34,10,'envio','tb_entregas',1,'Documento de estágio: Termo de Compromisso de Estágio','127.0.0.1','2026-12-01 13:59:10');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (35,10,'envio','tb_entregas',2,'Documento de estágio: Plano de Atividades de Estágio','127.0.0.1','2026-12-01 13:59:10');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (36,10,'envio','tb_entregas',3,'Documento de estágio: Apólice de seguro contra acidentes pessoais','127.0.0.1','2026-12-01 13:59:11');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (37,5,'login','tb_usuarios',5,'Entrou no sistema','127.0.0.1','2026-12-01 13:59:12');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (38,5,'avaliacao','tb_entregas',1,'Termo de Compromisso de Estágio: Aprovado','127.0.0.1','2026-12-01 13:59:13');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (39,5,'avaliacao','tb_entregas',2,'Plano de Atividades de Estágio: Aprovado','127.0.0.1','2026-12-01 13:59:14');
INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES (40,10,'login','tb_usuarios',10,'Entrou no sistema','127.0.0.1','2026-12-01 13:59:20');

SET FOREIGN_KEY_CHECKS = 1;
