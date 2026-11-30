<?php
    session_start();
    require_once("conecta.php");
    require_once("funcoes.php");
    verifica_login();
    $telefone = limpa($_POST['txttelefone'] ?? "");
    $whats = isset($_POST['ckwhats']) ? 1 : 0;
    $telefone_opcional = in_array($_SESSION['nivel'], array("admin", "coordenacao"));
    if(($telefone == "" && !$telefone_opcional) ||
       ($telefone != "" && !in_array(strlen(telefone_digitos($telefone)), array(10, 11)))){
        $_SESSION['erro'] = $telefone_opcional
            ? "Informe um telefone válido com DDD (10 ou 11 dígitos) ou deixe em branco."
            : "Informe um telefone válido com DDD (10 ou 11 dígitos).";
        header("location: perfil_alt.php");
        exit;
    }
    $telefone = ($telefone == "") ? "" : telefone_formatado($telefone);
    if($whats == 1 && telefone_whatsapp($telefone) == ""){
        $_SESSION['erro'] = "Para receber avisos por WhatsApp, informe um celular válido com DDD.";
        header("location: perfil_alt.php");
        exit;
    }
    $sql = "UPDATE tb_usuarios SET telefone = ?, aviso_whatsapp = ? WHERE id_usuario = ?";
    $stmt = mysqli_stmt_init($con);
    mysqli_stmt_prepare($stmt, $sql);
    mysqli_stmt_bind_param($stmt, "sii", $telefone, $whats, $_SESSION['id_usuario']);
    mysqli_stmt_execute($stmt);
    registra_auditoria($con, "alteracao", "tb_usuarios", $_SESSION['id_usuario'], "Atualizou os próprios dados de contato");
    $_SESSION['msg'] = "Dados salvos.";
    header("location: perfil_alt.php");
?>
