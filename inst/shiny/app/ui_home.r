# Página inicial: o que o app faz e os quatro passos do fluxo de trabalho
local({
 step <- function(n, icon_name, title, text, target){
  bslib::card(class = "edm-step",
   bslib::card_body(
    div(class = "edm-step-head",
     span(class = "edm-step-n", n), icon(icon_name)),
    h5(L(title)),
    p(class = "text-muted", L(text))),
   bslib::card_footer(
    actionButton(paste0("go_", target), L("home_go"), icon = icon("arrow-right"),
     class = "btn-outline-primary btn-sm")))
 }

 bslib::nav_panel(title = NULL, value = "home", icon = icon("house"),
  div(class = "edm-page",
   div(class = "edm-hero",
    h1(L("titulo")),
    p(class = "lead", L("home_intro"))),
   bslib::layout_column_wrap(width = "220px",
    step(1, "user-plus", "home_step1_t", "home_step1", "newbank"),
    step(2, "pen-to-square", "home_step2_t", "home_step2", "write"),
    step(3, "file-lines", "home_step3_t", "home_step3", "exam"),
    step(4, "list-check", "home_step4_t", "home_step4", "grade")),
   p(class = "text-muted small mt-4",
    L("home_datadir"), code(normalizePath(edm_dir, winslash = "\\", mustWork = FALSE)))
  ))
})
