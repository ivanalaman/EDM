# Modelos em LaTeX: o professor edita o código-fonte e salva como .Rnw
local({
 template <- function(n, title, output_id){
  bslib::nav_panel(L(title),
   uiOutput(output_id),
   div(class = "mt-2",
    tags$button(type = "button", class = "btn btn-primary",
     onclick = sprintf("EDM.saveTextArea('inputTextToSave%d')", n),
     icon("download"), L("bsalvar"))))
 }

 bslib::nav_panel(L("mninterativo"), value = "latex", icon = icon("code"),
  bslib::navset_card_underline(
   template(1, "tquestaoa", "exeabertat"),
   template(2, "tquestaon", "exeabertan"),
   template(3, "tquestaom", "exemultiplaes"),
   template(4, "tquestaos", "exeunicaes"),
   template(5, "associacao", "exeassociacao"),
   template(6, "mista", "exemista")))
})
