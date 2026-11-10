# Texto no idioma escolhido (ver txt() em global.r); {1}, {2}... recebem os argumentos seguintes
tr <- function(key, ...) txt(key, input$language, ...)

# Linha "onde a pasta está" para as mensagens de criação/atualização
msg_path <- function(path, label_key){
  p(strong(tr(label_key)), br(),
    code(normalizePath(path, winslash = "\\", mustWork = FALSE)))
}


# Opções das tabelas (DT) com os textos no idioma escolhido
dt_options <- function(...){
  c(list(language = list(
    search = tr("dt_search"), lengthMenu = tr("dt_length"), info = tr("dt_info"),
    infoEmpty = tr("dt_info_empty"), infoFiltered = tr("dt_info_filtered"),
    zeroRecords = tr("dt_zero"), emptyTable = tr("dt_empty"),
    paginate = list(previous = tr("dt_previous"), `next` = tr("dt_next")))),
    list(...))
}
