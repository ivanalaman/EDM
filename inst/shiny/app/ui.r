# Define UI for dataset viewer application
shinyUI(
 navbarPage(
  title = "",#sem marca na barra de menus; o nome da aba do navegador vem de windowTitle
  windowTitle = "EDM - Exams Database Manager",
  id = "navbar",
  theme = "bootstrap.css",
  header = tagList(
   tags$head(tags$style(HTML("
     .shiny-text-output {
      background-color:#fff;
     }
     "))),
   shinyjs::useShinyjs()
  ),
     source("ui_home.r",local=TRUE)$value,
     source("ui_create_remove_bd.r",local=TRUE)$value,
     source("ui_create_newcourse_matter.r",local=TRUE)$value,
     #tabPanel(uiOutput("envbanco")),
     source("ui_prog_quizz.r",local=TRUE)$value,
     source("ui_use_bd.r",local=TRUE)$value,
     source("ui_correct_offline.r",local=TRUE)$value,
     source("ui_update_bd.r",local=TRUE)$value, 
     tabPanel(uiOutput("tutorial"),
      uiOutput("up_guide")),
     #      tabPanel("Debug",
     #       verbatimTextOutput("teste")),
     source("ui_update_app.r",local=TRUE)$value,
     #tabPanel(title="",value="closeapp",icon=icon("power-off")),
     source("ui_poweroff.r",local=TRUE)$value
     ))
