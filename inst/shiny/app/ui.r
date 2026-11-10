# A interface é montada a cada acesso, já no idioma escolhido (ver pick_lang em global.r).
# Os rótulos são texto fixo: trocar de idioma recarrega a página com ?lang=xx.
function(req){

 lang <- pick_lang(req)
 L <- function(key, ...) txt(key, lang, ...)

 # Fontes do sistema: nada é baixado da internet (o app precisa funcionar offline)
 theme <- bslib::bs_theme(version = 5, preset = "shiny",
  primary = "#1f6f9f",
  base_font = bslib::font_collection("system-ui", "-apple-system", "Segoe UI", "Roboto", "Helvetica Neue", "Arial", "sans-serif"),
  code_font = bslib::font_collection("Consolas", "SFMono-Regular", "Menlo", "monospace"))

 # um item por coluna de translation.csv; a bandeira www/<idioma>.png é opcional
 language_items <- lapply(languages, function(l){
  bslib::nav_item(tags$a(class = paste("dropdown-item", if(l == lang) "active"),
   href = paste0("?lang=", l),
   if(file.exists(file.path("www", paste0(l, ".png")))) img(src = paste0(l, ".png"), height = 18, style = "margin-right:.5em"),
   txt("_name", l)))
 })

 bslib::page_navbar(
  id = "navbar",
  # a marca leva de volta à página inicial
  title = actionLink("go_home", tagList(icon("book-open"), L("gbq")), class = "edm-brand", title = L("titulo")),
  selected = "home",
  window_title = "EDM - Exams Database Manager",
  lang = txt("_html", lang),
  theme = theme,
  fillable = FALSE,
  header = tagList(
   shinyjs::useShinyjs(),
   tags$head(
    tags$link(rel = "stylesheet", href = "edm.css"),
    tags$script(src = "edm.js")),
   # idioma atual, lido pelo servidor como input$language
   div(style = "display:none", textInput("language", NULL, lang))
  ),

  source("ui_home.r", local = TRUE)$value,

  bslib::nav_menu(L("menu_bank"), icon = icon("database"), value = "menu_bank",
   source("ui_create_bd.r", local = TRUE)$value,
   source("ui_create_newcourse_matter.r", local = TRUE)$value,
   source("ui_prog_quizz.r", local = TRUE)$value,
   source("ui_update_bd.r", local = TRUE)$value,
   source("ui_remove_bd.r", local = TRUE)$value
  ),

  source("ui_use_bd.r", local = TRUE)$value,
  source("ui_correct_offline.r", local = TRUE)$value,

  bslib::nav_spacer(),

  bslib::nav_panel(L("menu_help"), value = "help", icon = icon("circle-question"),
   div(class = "edm-page edm-narrow edm-text",
    uiOutput("up_guide"))),

  do.call(bslib::nav_menu, c(
   list(L("menu_settings"), icon = icon("gear"), value = "menu_settings", align = "right",
    L("menu_language")),
   language_items,
   list("----",
    source("ui_update_app.r", local = TRUE)$value,
    bslib::nav_item(actionLink("refreshapp", L("menu_restart"), icon = icon("rotate"), class = "dropdown-item")),
    bslib::nav_item(actionLink("closeapp", L("menu_close"), icon = icon("power-off"), class = "dropdown-item",
     onclick = sprintf("EDM.closed(%s)", jsonlite::toJSON(L("app_closed"), auto_unbox = TRUE)))))
  ))
 )
}
