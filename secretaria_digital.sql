-- phpMyAdmin SQL Dump
-- version 6.0.0-dev+20261123.5add5a93ad
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 30/11/2026 às 20:15
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.5.7

CREATE DATABASE IF NOT EXISTS `secretaria_digital`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;
USE `secretaria_digital`;

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `secretaria_digital`
--

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_anexos`
--
CREATE TABLE `tb_anexos` (
  `id_anexo` int(11) NOT NULL,
  `id_chamado` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `nome_original` varchar(255) NOT NULL,
  `arquivo` varchar(255) NOT NULL,
  `tamanho` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_anexos`
--

INSERT INTO `tb_anexos` (`id_anexo`, `id_chamado`, `id_usuario`, `nome_original`, `arquivo`, `tamanho`, `criado_em`) VALUES
(1, 1, 1, 'Comprovante demonstrativo.pdf', 'comprovante.pdf', 614, '2026-11-24 20:53:48'),
(2, 3, 1, 'Formulário demonstrativo.pdf', 'formulario.pdf', 617, '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_auditoria`
--
CREATE TABLE `tb_auditoria` (
  `id_auditoria` int(11) NOT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `acao` varchar(60) NOT NULL,
  `tabela` varchar(60) DEFAULT NULL,
  `id_registro` int(11) DEFAULT NULL,
  `detalhes` varchar(255) DEFAULT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_auditoria`
--

INSERT INTO `tb_auditoria` (`id_auditoria`, `id_usuario`, `acao`, `tabela`, `id_registro`, `detalhes`, `ip`, `criado_em`) VALUES
(1, 2, 'teste', 'tb_chamados', 1, 'TESTE: registro sintético; não representa uma ação real.', '127.0.0.1', '2026-11-24 20:53:49'),
(2, 2, 'teste', 'tb_anexos', 1, 'TESTE: anexo sintético; não representa uma ação real.', '127.0.0.1', '2026-11-24 20:53:49'),
(3, 17, 'configuracao_inicial', 'tb_usuarios', 17, 'Administrador criado no primeiro acesso', '::1', '2026-11-24 20:56:53'),
(4, 17, 'alteracao', 'tb_usuarios', 2, 'Usuário sofia.martins', '::1', '2026-11-24 20:58:11'),
(5, 17, 'exclusao', 'tb_usuarios', 8, 'Usuário excluído', '::1', '2026-11-24 20:58:25'),
(6, 17, 'cadastro', 'tb_cursos', 7, 'Curso TESTE', '::1', '2026-11-24 20:58:43'),
(7, 17, 'exclusao', 'tb_cursos', 7, 'Curso excluído', '::1', '2026-11-24 20:58:50');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_avisos`
--
CREATE TABLE `tb_avisos` (
  `id_aviso` int(11) NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `texto` text NOT NULL,
  `imagem` varchar(255) DEFAULT NULL,
  `publicado` tinyint(1) NOT NULL DEFAULT 1,
  `exibir_ate` date DEFAULT NULL,
  `id_autor` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_avisos`
--

INSERT INTO `tb_avisos` (`id_aviso`, `titulo`, `texto`, `imagem`, `publicado`, `exibir_ate`, `id_autor`, `criado_em`, `atualizado_em`) VALUES
(1, 'Consulte os comunicados acadêmicos', 'Acompanhe os comunicados oficiais e o calendário acadêmico para verificar prazos, atividades e orientações da unidade.', NULL, 1, NULL, 2, '2026-11-24 20:53:48', '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_chamados`
--
CREATE TABLE `tb_chamados` (
  `id_chamado` int(11) NOT NULL,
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
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Despejando dados para a tabela `tb_chamados`
--

INSERT INTO `tb_chamados` (`id_chamado`, `id_aluno`, `id_tipo`, `id_responsavel`, `assunto`, `descricao`, `status`, `prazo`, `parecer`, `id_parecerista`, `parecer_em`, `aguardando_desde`, `ultimo_lembrete`, `avaliacao`, `criado_em`, `atualizado_em`) VALUES
(1, 1, 1, 2, 'Solicitação aberta (Mário)', 'Registro sintético para demonstração do status aberto.', 'aberto', '2026-11-29', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(2, 1, 2, 2, 'Em análise (Mário)', 'Registro sintético para demonstração do status em análise.', 'em_analise', '2026-11-29', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(3, 1, 1, 2, 'Aguardando aluno (Mário)', 'Registro sintético para demonstração do status aguardando aluno.', 'aguardando_aluno', '2026-11-29', NULL, NULL, NULL, '2026-11-24 20:53:48', NULL, NULL, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(4, 1, 2, 2, 'Aguardando coordenação (Mário)', 'Registro sintético para demonstração do status aguardando coordenação.', 'aguardando_coordenacao', '2026-12-04', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(5, 1, 1, 2, 'Deferido (Mário)', 'Registro sintético para demonstração do status deferido.', 'deferido', '2026-12-09', 'Parecer fictício de demonstração.', 4, '2026-11-24 20:53:48', NULL, NULL, NULL, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(6, 1, 2, 2, 'Indeferido (Mário)', 'Registro sintético para demonstração do status indeferido.', 'indeferido', '2026-12-04', 'Parecer fictício de demonstração.', 4, '2026-11-24 20:53:48', NULL, NULL, NULL, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(7, 1, 2, 2, 'Concluído (Mário)', 'Registro sintético para demonstração do status concluído.', 'concluido', '2026-11-29', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-24 20:53:48', '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_chat`
--
CREATE TABLE `tb_chat` (
  `id_chat` int(11) NOT NULL,
  `id_remetente` int(11) NOT NULL,
  `id_destinatario` int(11) DEFAULT NULL,
  `mensagem` varchar(1000) NOT NULL,
  `lida` tinyint(1) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_chat_geral_lido`
--
CREATE TABLE `tb_chat_geral_lido` (
  `id_usuario` int(11) NOT NULL,
  `ultimo_id` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_configuracoes`
--
CREATE TABLE `tb_configuracoes` (
  `chave` varchar(60) NOT NULL,
  `valor` text DEFAULT NULL,
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_cursos`
--
CREATE TABLE `tb_cursos` (
  `id_curso` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `sigla` varchar(10) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_cursos`
--

INSERT INTO `tb_cursos` (`id_curso`, `nome`, `sigla`, `ativo`, `criado_em`) VALUES
(1, 'Análise e Desenvolvimento de Sistemas', 'ADS', 1, '2026-11-24 20:53:48'),
(2, 'Administração', 'ADM', 1, '2026-11-24 20:53:48'),
(3, 'Gestão Empresarial', 'GE', 1, '2026-11-24 20:53:48'),
(4, 'Gestão Comercial', 'GC', 1, '2026-11-24 20:53:48'),
(5, 'Gestão da Produção Industrial', 'GPI', 1, '2026-11-24 20:53:48'),
(6, 'Segurança da Informação', 'SI', 1, '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_documentos`
--
CREATE TABLE `tb_documentos` (
  `id_documento` int(11) NOT NULL,
  `codigo` char(16) NOT NULL,
  `id_aluno` int(11) NOT NULL,
  `tipo` enum('matricula','frequencia') NOT NULL,
  `emitido_em` datetime NOT NULL DEFAULT current_timestamp(),
  `valido_ate` date NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_documentos`
--

INSERT INTO `tb_documentos` (`id_documento`, `codigo`, `id_aluno`, `tipo`, `emitido_em`, `valido_ate`, `ativo`) VALUES
(1, '4F95E96FF5577B19', 13, 'matricula', '2026-11-24 20:53:48', '2026-12-24', 0),
(2, 'A7356C65EBEC0AD1', 15, 'matricula', '2026-11-24 20:53:48', '2026-12-24', 0),
(3, 'D3E7BCB1D6FE6F97', 14, 'matricula', '2026-11-24 20:53:48', '2026-12-24', 0),
(4, '047F14156584F4CB', 11, 'matricula', '2026-11-24 20:53:48', '2026-12-24', 0),
(5, '94E46EA79C101EF9', 1, 'matricula', '2026-11-24 20:53:48', '2026-12-24', 0),
(6, '36B9766775344B1D', 10, 'matricula', '2026-11-24 20:53:48', '2026-12-24', 0),
(7, '6ABB18AF9D1E73A2', 12, 'matricula', '2026-11-24 20:53:48', '2026-12-24', 0);

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_entregas`
--
CREATE TABLE `tb_entregas` (
  `id_entrega` int(11) NOT NULL,
  `id_estagio` int(11) NOT NULL,
  `id_etapa` int(11) NOT NULL,
  `arquivo` varchar(255) NOT NULL,
  `nome_original` varchar(255) NOT NULL,
  `tamanho` int(11) NOT NULL,
  `status` enum('enviado','aprovado','correcao') NOT NULL DEFAULT 'enviado',
  `observacao` varchar(500) DEFAULT NULL,
  `id_avaliador` int(11) DEFAULT NULL,
  `avaliado_em` datetime DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_estagios`
--
CREATE TABLE `tb_estagios` (
  `id_estagio` int(11) NOT NULL,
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
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ;

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_etapas`
--
CREATE TABLE `tb_etapas` (
  `id_etapa` int(11) NOT NULL,
  `nome` varchar(120) NOT NULL,
  `descricao` text DEFAULT NULL,
  `ordem` smallint(6) NOT NULL DEFAULT 1,
  `prazo_dias` smallint(6) DEFAULT NULL,
  `obrigatoria` tinyint(1) NOT NULL DEFAULT 1,
  `modelo` varchar(255) DEFAULT NULL,
  `modelo_nome` varchar(255) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_faq`
--
CREATE TABLE `tb_faq` (
  `id_faq` int(11) NOT NULL,
  `pergunta` varchar(255) NOT NULL,
  `resposta` text NOT NULL,
  `categoria` varchar(60) DEFAULT NULL,
  `palavras_chave` varchar(255) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `id_autor` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `atualizado_em` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_faq`
--

INSERT INTO `tb_faq` (`id_faq`, `pergunta`, `resposta`, `categoria`, `palavras_chave`, `ativo`, `id_autor`, `criado_em`, `atualizado_em`) VALUES
(1, 'Como solicito uma declaração?', 'Acesse a área de requerimentos, selecione a declaração desejada e acompanhe o andamento pelo sistema.', 'Requerimentos', 'declaração, matrícula, frequência', 1, 2, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(2, 'Como acompanho uma solicitação?', 'Acesse seus chamados no sistema para consultar o status e as mensagens da secretaria.', 'Requerimentos', 'chamado, solicitação, status, acompanhamento', 1, 2, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(3, 'Como solicito aproveitamento de estudos?', 'Abra um requerimento de aproveitamento e anexe os documentos solicitados. A análise depende da documentação e dos procedimentos acadêmicos vigentes.', 'Requerimentos', 'aproveitamento, estudos, disciplinas, histórico', 1, 2, '2026-11-24 20:53:48', '2026-11-24 20:53:48'),
(4, 'Onde consulto prazos e calendário acadêmico?', 'Consulte o calendário acadêmico e os comunicados oficiais da unidade. Em caso de dúvida, entre em contato com a secretaria.', 'Informações acadêmicas', 'prazo, calendário, secretaria', 1, 2, '2026-11-24 20:53:48', '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_historico`
--
CREATE TABLE `tb_historico` (
  `id_historico` int(11) NOT NULL,
  `id_chamado` int(11) NOT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `acao` varchar(100) NOT NULL,
  `status_anterior` varchar(30) DEFAULT NULL,
  `status_novo` varchar(30) DEFAULT NULL,
  `observacao` varchar(255) DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_historico`
--

INSERT INTO `tb_historico` (`id_historico`, `id_chamado`, `id_usuario`, `acao`, `status_anterior`, `status_novo`, `observacao`, `criado_em`) VALUES
(1, 1, NULL, 'Carga de demonstração', NULL, 'aberto', 'Registro sintético para revisão; não representa uma ação real.', '2026-11-24 20:53:48'),
(2, 2, NULL, 'Carga de demonstração', NULL, 'em_analise', 'Registro sintético para revisão; não representa uma ação real.', '2026-11-24 20:53:48'),
(3, 3, NULL, 'Carga de demonstração', NULL, 'aguardando_aluno', 'Registro sintético para revisão; não representa uma ação real.', '2026-11-24 20:53:48'),
(4, 4, NULL, 'Carga de demonstração', NULL, 'aguardando_coordenacao', 'Registro sintético para revisão; não representa uma ação real.', '2026-11-24 20:53:48'),
(5, 5, NULL, 'Carga de demonstração', NULL, 'deferido', 'Registro sintético para revisão; não representa uma ação real.', '2026-11-24 20:53:48'),
(6, 6, NULL, 'Carga de demonstração', NULL, 'indeferido', 'Registro sintético para revisão; não representa uma ação real.', '2026-11-24 20:53:48'),
(7, 7, NULL, 'Carga de demonstração', NULL, 'concluido', 'Registro sintético para revisão; não representa uma ação real.', '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_mensagens`
--
CREATE TABLE `tb_mensagens` (
  `id_mensagem` int(11) NOT NULL,
  `id_chamado` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `mensagem` text NOT NULL,
  `interna` tinyint(1) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_mensagens`
--

INSERT INTO `tb_mensagens` (`id_mensagem`, `id_chamado`, `id_usuario`, `mensagem`, `interna`, `criado_em`) VALUES
(1, 1, 1, 'Mensagem sintética: solicito a declaração de matrícula.', 0, '2026-11-24 20:53:48'),
(2, 2, 1, 'Mensagem sintética: solicito a declaração de frequência.', 0, '2026-11-24 20:53:48'),
(3, 3, 1, 'Mensagem sintética: solicito orientação sobre a declaração.', 0, '2026-11-24 20:53:48'),
(4, 4, 1, 'Mensagem sintética: solicito análise da declaração de frequência.', 0, '2026-11-24 20:53:48'),
(5, 5, 1, 'Mensagem sintética: solicito a declaração de matrícula.', 0, '2026-11-24 20:53:48'),
(6, 6, 1, 'Mensagem sintética: solicito a declaração de frequência.', 0, '2026-11-24 20:53:48'),
(7, 7, 1, 'Mensagem sintética: solicito a declaração de frequência.', 0, '2026-11-24 20:53:48'),
(8, 3, 2, 'Mensagem sintética: aguardamos o complemento das informações.', 0, '2026-11-24 20:53:48'),
(9, 4, 2, 'Nota interna sintética para a coordenação.', 1, '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_notificacoes`
--
CREATE TABLE `tb_notificacoes` (
  `id_notificacao` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `id_chamado` int(11) DEFAULT NULL,
  `canal` enum('sistema','email','whatsapp') NOT NULL DEFAULT 'sistema',
  `mensagem` varchar(255) NOT NULL,
  `lida` tinyint(1) NOT NULL DEFAULT 0,
  `enviada` tinyint(1) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_notificacoes`
--

INSERT INTO `tb_notificacoes` (`id_notificacao`, `id_usuario`, `id_chamado`, `canal`, `mensagem`, `lida`, `enviada`, `criado_em`) VALUES
(1, 1, 3, 'sistema', 'Notificação sintética: o chamado demonstrativo aguarda sua resposta.', 0, 0, '2026-11-24 20:53:49'),
(2, 4, 4, 'sistema', 'Notificação sintética: há um chamado demonstrativo aguardando parecer.', 0, 0, '2026-11-24 20:53:49');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_respostas`
--
CREATE TABLE `tb_respostas` (
  `id_resposta` int(11) NOT NULL,
  `titulo` varchar(100) NOT NULL,
  `texto` text NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `id_autor` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_respostas`
--

INSERT INTO `tb_respostas` (`id_resposta`, `titulo`, `texto`, `ativo`, `id_autor`, `criado_em`) VALUES
(1, 'Solicitação recebida', 'Sua solicitação foi recebida pela secretaria. Acompanhe as atualizações e eventuais pedidos de informação pelo sistema.', 1, 2, '2026-11-24 20:53:48'),
(2, 'Documento pendente', 'Para dar continuidade à solicitação, envie os documentos indicados na mensagem do chamado.', 1, 2, '2026-11-24 20:53:48'),
(3, 'Consulte o calendário acadêmico', 'Os prazos dependem do calendário e dos procedimentos acadêmicos vigentes. Consulte os comunicados oficiais ou procure a secretaria.', 1, 2, '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_tipos`
--
CREATE TABLE `tb_tipos` (
  `id_tipo` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `descricao` text DEFAULT NULL,
  `documentos_exigidos` varchar(255) DEFAULT NULL,
  `prazo_dias` smallint(6) NOT NULL DEFAULT 5,
  `precisa_coordenacao` tinyint(1) NOT NULL DEFAULT 0,
  `exige_anexo` tinyint(1) NOT NULL DEFAULT 0,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_tipos`
--

INSERT INTO `tb_tipos` (`id_tipo`, `nome`, `descricao`, `documentos_exigidos`, `prazo_dias`, `precisa_coordenacao`, `exige_anexo`, `ativo`, `criado_em`) VALUES
(1, 'Declaração de matrícula', 'Solicitação de declaração de matrícula.', NULL, 5, 0, 0, 1, '2026-11-24 20:53:48'),
(2, 'Declaração de frequência', 'Solicitação de declaração de frequência.', NULL, 5, 0, 0, 1, '2026-11-24 20:53:48'),
(3, 'Revisão de nota', 'Solicitação de revisão de nota de avaliação.', 'Comprovante ou avaliação relacionada, se disponível', 10, 1, 1, 1, '2026-11-24 20:53:48'),
(4, 'Aproveitamento de estudos', 'Solicitação de análise de estudos anteriores.', 'Histórico escolar e ementas das disciplinas', 15, 1, 1, 1, '2026-11-24 20:53:48'),
(5, 'Trancamento de matrícula', 'Solicitação de trancamento de matrícula.', 'Documentação comprobatória, se aplicável', 10, 1, 1, 1, '2026-11-24 20:53:48');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_usuarios`
--
CREATE TABLE `tb_usuarios` (
  `id_usuario` int(11) NOT NULL,
  `nome` varchar(120) NOT NULL,
  `login` varchar(50) NOT NULL,
  `senha` varchar(255) NOT NULL,
  `email` varchar(120) NOT NULL,
  `nivel` enum('aluno','secretaria','coordenacao','admin') NOT NULL,
  `id_curso` int(11) DEFAULT NULL,
  `ra` varchar(20) DEFAULT NULL,
  `semestre` tinyint(4) DEFAULT NULL,
  `telefone` varchar(20) NOT NULL,
  `aviso_whatsapp` tinyint(1) NOT NULL DEFAULT 0,
  `aviso_email` tinyint(1) NOT NULL DEFAULT 1,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_usuarios`
--

INSERT INTO `tb_usuarios` (`id_usuario`, `nome`, `login`, `senha`, `email`, `nivel`, `id_curso`, `ra`, `semestre`, `telefone`, `aviso_whatsapp`, `aviso_email`, `ativo`, `criado_em`) VALUES
(1, 'Mário Ambrósio', 'mario.ambrosio', '24a1d4d64b9b7f18e177ce6dce143697a23c52213f40041cea2d298f18bc8828', 'mario.ambrosio@secretariadigital.local', 'aluno', 1, '20250001', 3, '(00) 00000-0001', 0, 1, 1, '2026-11-24 20:53:48'),
(2, 'Sofia Martins', 'sofia.martins', '8ba7aeff322071c2996b3a46c45d23ef5f07ad625d710a851c292f16e4f2f04f', 'sofia.martins@secretariadigital.local', 'secretaria', NULL, NULL, NULL, '(00) 00000-0000', 0, 1, 1, '2026-11-24 20:53:48'),
(3, 'Marcos Ribeiro', 'marcos.ribeiro', '292ce141957788432051163cbda31ac4ef6c79d757f59f8420269b494776e9be', 'marcos.ribeiro@secretariadigital.local', 'coordenacao', 2, NULL, NULL, '(00) 00000-0000', 0, 1, 0, '2026-11-24 20:53:48'),
(4, 'Renata Almeida', 'renata.almeida', 'e3ad2f881b8a29a82b9ad21b27457cd9f11bba0cd941fb51ea2e35bc93f022e4', 'renata.almeida@secretariadigital.local', 'coordenacao', 1, NULL, NULL, '(00) 00000-0000', 0, 1, 0, '2026-11-24 20:53:48'),
(5, 'Caio Nogueira', 'caio.nogueira', '6b72fa5580ddb1ae837112ab132b7baa36edf4c7dfa91bd784b79a0c1221b811', 'caio.nogueira@secretariadigital.local', 'coordenacao', 4, NULL, NULL, '(00) 00000-0000', 0, 1, 0, '2026-11-24 20:53:48'),
(6, 'Helena Duarte', 'helena.duarte', '2d477de604588a63dcee20b857377f83ce239bbb8a248382add6dbcd03c82bf2', 'helena.duarte@secretariadigital.local', 'coordenacao', 3, NULL, NULL, '(00) 00000-0000', 0, 1, 0, '2026-11-24 20:53:48'),
(7, 'Lívia Monteiro', 'livia.monteiro', 'f557147a9c2cc830b6f49bc838b0a2ded64f53ac2a8d0f59b78039d3fb215e79', 'livia.monteiro@secretariadigital.local', 'coordenacao', 5, NULL, NULL, '(00) 00000-0000', 0, 1, 0, '2026-11-24 20:53:48'),
(10, 'Pedro Azevedo', 'pedro.azevedo', 'e66d2d3635a901facc4dc4d61ec31fa827810b45c79bc4f32a66bbd4f2db690b', 'pedro.azevedo@secretariadigital.local', 'aluno', 2, '20250003', 4, '(00) 00000-0003', 0, 1, 0, '2026-11-24 20:53:48'),
(11, 'Lara Mendonça', 'lara.mendonca', '1975ebb02f86baafaed697b370599592b49edb4b23fe8705273560733b0e9a57', 'lara.mendonca@secretariadigital.local', 'aluno', 1, '20250002', 2, '(00) 00000-0002', 0, 1, 0, '2026-11-24 20:53:48'),
(12, 'Rafael Campos', 'rafael.campos', '420a8f15b9486783135b56a53927f813dfbb5df4834496d7b30fc42650393b57', 'rafael.campos@secretariadigital.local', 'aluno', 4, '20250005', 5, '(00) 00000-0005', 0, 1, 0, '2026-11-24 20:53:48'),
(13, 'Camila Tavares', 'camila.tavares', 'f663b73629a61b2d4d677fd917c684ea64f3046bd9725fa9cec0f96e80f39efd', 'camila.tavares@secretariadigital.local', 'aluno', 3, '20250004', 3, '(00) 00000-0004', 0, 1, 0, '2026-11-24 20:53:48'),
(14, 'Isabela Freire', 'isabela.freire', '2ea29edc1da7a1710be161e31e75d55c53ab53d0ebf8182c02abe10a13440cce', 'isabela.freire@secretariadigital.local', 'aluno', 5, '20250006', 6, '(00) 00000-0006', 0, 1, 0, '2026-11-24 20:53:48'),
(15, 'Diego Barros', 'diego.barros', '1656991670ab379622a5c735e98726e1bb6ee341f1c762aec21a3c6947d78a0a', 'diego.barros@secretariadigital.local', 'aluno', 6, '20250007', 1, '(00) 00000-0007', 0, 1, 0, '2026-11-24 20:53:48'),
(17, 'Samanta Santos', 'samanta.santos', '$2y$12$cr3RykF7qr7Z8atdLp6SqOuhCasza6JA7kG0dEFYHWVWXXTermq9O', 'samanta.santos@secretariadigital.local', 'admin', NULL, NULL, NULL, '2121212121221212', 0, 1, 1, '2026-11-24 20:56:53');

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `tb_anexos`
--
ALTER TABLE `tb_anexos`
  ADD PRIMARY KEY (`id_anexo`),
  ADD KEY `fk_anexos_chamado` (`id_chamado`),
  ADD KEY `fk_anexos_usuario` (`id_usuario`);

--
-- Índices de tabela `tb_auditoria`
--
ALTER TABLE `tb_auditoria`
  ADD PRIMARY KEY (`id_auditoria`),
  ADD KEY `idx_auditoria_data` (`criado_em`),
  ADD KEY `fk_auditoria_usuario` (`id_usuario`);

--
-- Índices de tabela `tb_avisos`
--
ALTER TABLE `tb_avisos`
  ADD PRIMARY KEY (`id_aviso`),
  ADD KEY `fk_avisos_autor` (`id_autor`);

--
-- Índices de tabela `tb_chamados`
--
ALTER TABLE `tb_chamados`
  ADD PRIMARY KEY (`id_chamado`),
  ADD KEY `idx_chamados_status` (`status`),
  ADD KEY `idx_chamados_prazo` (`prazo`),
  ADD KEY `fk_chamados_aluno` (`id_aluno`),
  ADD KEY `fk_chamados_tipo` (`id_tipo`),
  ADD KEY `fk_chamados_responsavel` (`id_responsavel`),
  ADD KEY `fk_chamados_parecerista` (`id_parecerista`);

--
-- Índices de tabela `tb_chat`
--
ALTER TABLE `tb_chat`
  ADD PRIMARY KEY (`id_chat`),
  ADD KEY `idx_chat_conversa` (`id_destinatario`,`id_remetente`),
  ADD KEY `fk_chat_remetente` (`id_remetente`);

--
-- Índices de tabela `tb_chat_geral_lido`
--
ALTER TABLE `tb_chat_geral_lido`
  ADD PRIMARY KEY (`id_usuario`);

--
-- Índices de tabela `tb_configuracoes`
--
ALTER TABLE `tb_configuracoes`
  ADD PRIMARY KEY (`chave`);

--
-- Índices de tabela `tb_cursos`
--
ALTER TABLE `tb_cursos`
  ADD PRIMARY KEY (`id_curso`),
  ADD UNIQUE KEY `uk_cursos_sigla` (`sigla`);

--
-- Índices de tabela `tb_documentos`
--
ALTER TABLE `tb_documentos`
  ADD PRIMARY KEY (`id_documento`),
  ADD UNIQUE KEY `uk_documentos_codigo` (`codigo`),
  ADD KEY `fk_documentos_aluno` (`id_aluno`);

--
-- Índices de tabela `tb_entregas`
--
ALTER TABLE `tb_entregas`
  ADD PRIMARY KEY (`id_entrega`),
  ADD KEY `idx_entregas_status` (`status`),
  ADD KEY `fk_entregas_estagio` (`id_estagio`),
  ADD KEY `fk_entregas_etapa` (`id_etapa`),
  ADD KEY `fk_entregas_avaliador` (`id_avaliador`);

--
-- Índices de tabela `tb_estagios`
--
ALTER TABLE `tb_estagios`
  ADD PRIMARY KEY (`id_estagio`),
  ADD KEY `fk_estagios_aluno` (`id_aluno`);

--
-- Índices de tabela `tb_etapas`
--
ALTER TABLE `tb_etapas`
  ADD PRIMARY KEY (`id_etapa`);

--
-- Índices de tabela `tb_faq`
--
ALTER TABLE `tb_faq`
  ADD PRIMARY KEY (`id_faq`),
  ADD KEY `fk_faq_autor` (`id_autor`);

--
-- Índices de tabela `tb_historico`
--
ALTER TABLE `tb_historico`
  ADD PRIMARY KEY (`id_historico`),
  ADD KEY `fk_historico_chamado` (`id_chamado`),
  ADD KEY `fk_historico_usuario` (`id_usuario`);

--
-- Índices de tabela `tb_mensagens`
--
ALTER TABLE `tb_mensagens`
  ADD PRIMARY KEY (`id_mensagem`),
  ADD KEY `fk_mensagens_chamado` (`id_chamado`),
  ADD KEY `fk_mensagens_usuario` (`id_usuario`);

--
-- Índices de tabela `tb_notificacoes`
--
ALTER TABLE `tb_notificacoes`
  ADD PRIMARY KEY (`id_notificacao`),
  ADD KEY `fk_notificacoes_usuario` (`id_usuario`),
  ADD KEY `fk_notificacoes_chamado` (`id_chamado`);

--
-- Índices de tabela `tb_respostas`
--
ALTER TABLE `tb_respostas`
  ADD PRIMARY KEY (`id_resposta`),
  ADD KEY `fk_respostas_autor` (`id_autor`);

--
-- Índices de tabela `tb_tipos`
--
ALTER TABLE `tb_tipos`
  ADD PRIMARY KEY (`id_tipo`),
  ADD UNIQUE KEY `uk_tipos_nome` (`nome`);

--
-- Índices de tabela `tb_usuarios`
--
ALTER TABLE `tb_usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `uk_usuarios_login` (`login`),
  ADD UNIQUE KEY `uk_usuarios_email` (`email`),
  ADD UNIQUE KEY `uk_usuarios_ra` (`ra`),
  ADD KEY `fk_usuarios_curso` (`id_curso`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `tb_anexos`
--
ALTER TABLE `tb_anexos`
  MODIFY `id_anexo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `tb_auditoria`
--
ALTER TABLE `tb_auditoria`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de tabela `tb_avisos`
--
ALTER TABLE `tb_avisos`
  MODIFY `id_aviso` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de tabela `tb_chamados`
--
ALTER TABLE `tb_chamados`
  MODIFY `id_chamado` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `tb_chat`
--
ALTER TABLE `tb_chat`
  MODIFY `id_chat` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `tb_cursos`
--
ALTER TABLE `tb_cursos`
  MODIFY `id_curso` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de tabela `tb_documentos`
--
ALTER TABLE `tb_documentos`
  MODIFY `id_documento` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de tabela `tb_entregas`
--
ALTER TABLE `tb_entregas`
  MODIFY `id_entrega` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `tb_estagios`
--
ALTER TABLE `tb_estagios`
  MODIFY `id_estagio` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `tb_etapas`
--
ALTER TABLE `tb_etapas`
  MODIFY `id_etapa` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `tb_faq`
--
ALTER TABLE `tb_faq`
  MODIFY `id_faq` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de tabela `tb_historico`
--
ALTER TABLE `tb_historico`
  MODIFY `id_historico` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de tabela `tb_mensagens`
--
ALTER TABLE `tb_mensagens`
  MODIFY `id_mensagem` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de tabela `tb_notificacoes`
--
ALTER TABLE `tb_notificacoes`
  MODIFY `id_notificacao` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `tb_respostas`
--
ALTER TABLE `tb_respostas`
  MODIFY `id_resposta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `tb_tipos`
--
ALTER TABLE `tb_tipos`
  MODIFY `id_tipo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `tb_usuarios`
--
ALTER TABLE `tb_usuarios`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `tb_anexos`
--
ALTER TABLE `tb_anexos`
  ADD CONSTRAINT `fk_anexos_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_anexos_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_auditoria`
--
ALTER TABLE `tb_auditoria`
  ADD CONSTRAINT `fk_auditoria_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_avisos`
--
ALTER TABLE `tb_avisos`
  ADD CONSTRAINT `fk_avisos_autor` FOREIGN KEY (`id_autor`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_chamados`
--
ALTER TABLE `tb_chamados`
  ADD CONSTRAINT `fk_chamados_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `tb_usuarios` (`id_usuario`),
  ADD CONSTRAINT `fk_chamados_parecerista` FOREIGN KEY (`id_parecerista`) REFERENCES `tb_usuarios` (`id_usuario`),
  ADD CONSTRAINT `fk_chamados_responsavel` FOREIGN KEY (`id_responsavel`) REFERENCES `tb_usuarios` (`id_usuario`),
  ADD CONSTRAINT `fk_chamados_tipo` FOREIGN KEY (`id_tipo`) REFERENCES `tb_tipos` (`id_tipo`);

--
-- Restrições para tabelas `tb_chat`
--
ALTER TABLE `tb_chat`
  ADD CONSTRAINT `fk_chat_destinatario` FOREIGN KEY (`id_destinatario`) REFERENCES `tb_usuarios` (`id_usuario`),
  ADD CONSTRAINT `fk_chat_remetente` FOREIGN KEY (`id_remetente`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_chat_geral_lido`
--
ALTER TABLE `tb_chat_geral_lido`
  ADD CONSTRAINT `fk_chatlido_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_documentos`
--
ALTER TABLE `tb_documentos`
  ADD CONSTRAINT `fk_documentos_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_entregas`
--
ALTER TABLE `tb_entregas`
  ADD CONSTRAINT `fk_entregas_avaliador` FOREIGN KEY (`id_avaliador`) REFERENCES `tb_usuarios` (`id_usuario`),
  ADD CONSTRAINT `fk_entregas_estagio` FOREIGN KEY (`id_estagio`) REFERENCES `tb_estagios` (`id_estagio`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_entregas_etapa` FOREIGN KEY (`id_etapa`) REFERENCES `tb_etapas` (`id_etapa`);

--
-- Restrições para tabelas `tb_estagios`
--
ALTER TABLE `tb_estagios`
  ADD CONSTRAINT `fk_estagios_aluno` FOREIGN KEY (`id_aluno`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_faq`
--
ALTER TABLE `tb_faq`
  ADD CONSTRAINT `fk_faq_autor` FOREIGN KEY (`id_autor`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_historico`
--
ALTER TABLE `tb_historico`
  ADD CONSTRAINT `fk_historico_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_historico_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_mensagens`
--
ALTER TABLE `tb_mensagens`
  ADD CONSTRAINT `fk_mensagens_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_mensagens_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_notificacoes`
--
ALTER TABLE `tb_notificacoes`
  ADD CONSTRAINT `fk_notificacoes_chamado` FOREIGN KEY (`id_chamado`) REFERENCES `tb_chamados` (`id_chamado`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_notificacoes_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_respostas`
--
ALTER TABLE `tb_respostas`
  ADD CONSTRAINT `fk_respostas_autor` FOREIGN KEY (`id_autor`) REFERENCES `tb_usuarios` (`id_usuario`);

--
-- Restrições para tabelas `tb_usuarios`
--
ALTER TABLE `tb_usuarios`
  ADD CONSTRAINT `fk_usuarios_curso` FOREIGN KEY (`id_curso`) REFERENCES `tb_cursos` (`id_curso`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
