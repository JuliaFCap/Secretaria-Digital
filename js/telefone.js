// Máscaras dos campos: telefone (classe js-telefone) e CNPJ (classe js-cnpj)
document.querySelectorAll(".js-telefone").forEach((campo) => {
    const formatarTelefone = () => {
        const digitos = campo.value.replace(/\D/g, "").slice(0, 11);
        if (digitos.length <= 2) {
            campo.value = digitos ? `(${digitos}` : "";
            return;
        }

        const ddd = digitos.slice(0, 2);
        const numero = digitos.slice(2);
        const limitePrefixo = digitos.length === 11 ? 5 : 4;
        campo.value = `(${ddd}) ${numero.slice(0, limitePrefixo)}`;
        if (numero.length > limitePrefixo) {
            campo.value += `-${numero.slice(limitePrefixo)}`;
        }
    };

    campo.addEventListener("input", formatarTelefone);
    formatarTelefone();
});

document.querySelectorAll(".js-cnpj").forEach((campo) => {
    const formatarCnpj = () => {
        const d = campo.value.replace(/\D/g, "").slice(0, 14);
        let v = d.slice(0, 2);
        if (d.length > 2) v += "." + d.slice(2, 5);
        if (d.length > 5) v += "." + d.slice(5, 8);
        if (d.length > 8) v += "/" + d.slice(8, 12);
        if (d.length > 12) v += "-" + d.slice(12, 14);
        campo.value = v;
    };

    campo.addEventListener("input", formatarCnpj);
    formatarCnpj();
});
