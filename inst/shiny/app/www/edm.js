// Funções do EDM usadas pela interface
var EDM = {
  // Salva o conteúdo de uma caixa de texto (modelos em LaTeX) como myfile.Rnw
  saveTextArea: function (id) {
    var text = document.getElementById(id).value;
    var a = document.createElement("a");
    a.download = "myfile.Rnw";
    a.href = URL.createObjectURL(new Blob([text], { type: "text/plain;charset=utf-8" }));
    a.style.display = "none";
    document.body.appendChild(a);
    a.click();
    setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
  },

  // Depois de "Fechar aplicativo" o R para: troca a página por um aviso
  closed: function (message) {
    setTimeout(function () {
      document.body.innerHTML = '<div class="edm-closed">' + message + '</div>';
    }, 300);
  }
};
