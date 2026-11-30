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
