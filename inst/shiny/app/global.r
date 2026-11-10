list.dirss <- function(path=".", pattern=NULL, all.dirs=FALSE,
                       full.names=FALSE, ignore.case=FALSE) {
  # use full.names=TRUE to pass to file.info
  all <- list.files(path, pattern, all.dirs,
                    full.names=TRUE, recursive=FALSE, ignore.case)
  dirs <- all[file.info(all)$isdir]
  # determine whether to return full names or just dir names
  if(isTRUE(full.names))
    return(dirs)
  else
    return(basename(dirs))
}

#++++++++++++++ Pasta de dados do usuário ++++++++++++++#
# Bancos de questões, cabeçalhos e o .who.txt ficam fora da pasta do pacote,
# para não se perderem ao reinstalar/atualizar o EDM.
# Padrão: ~/EDM (mude com startEDM(dir=...) ou options(EDM.dir=...)).

edm_dir <- normalizePath(getOption("EDM.dir", file.path(path.expand("~"),"EDM")),
                         winslash='/', mustWork=FALSE)
qbank_dir <- file.path(edm_dir,'questionbank')
sup_dir <- file.path(edm_dir,'sup')
who_file <- file.path(edm_dir,'.who.txt')
exams_dir <- file.path(edm_dir,'provas')#provas geradas (PDF/XML), separadas dos bancos
template_dir <- normalizePath('../../template', winslash='/')

# O exams transforma o caminho de cada .Rnw em um nome de arquivo (troca / por _).
# Com caminhos absolutos esse nome pode passar do limite de 260 caracteres do Windows,
# por isso as questões são passadas relativas ao questionbank, com ele como diretório de trabalho.
rel_qbank <- function(que) substring(que, nchar(qbank_dir) + 2)

# O código das questões .Rnw roda no ambiente global (o Sweave faz assim) e pode criar,
# alterar ou apagar variáveis que o app usa (qbank_dir, translation, ...). Ao terminar,
# o ambiente global volta ao que era; só a semente aleatória é mantida.
with_qbank <- function(expr){
  old <- setwd(qbank_dir)
  saved <- as.list(globalenv(), all.names = TRUE)
  saved[[".Random.seed"]] <- NULL
  on.exit({
    setwd(old)
    new <- setdiff(ls(globalenv(), all.names = TRUE), c(names(saved), ".Random.seed"))
    rm(list = new, envir = globalenv())
    for(n in names(saved)) assign(n, saved[[n]], envir = globalenv())
  })
  expr
}

# Na primeira execução copia o banco padrão e os cabeçalhos do pacote.
# Nas versões <= 1.1-1 os bancos do usuário ficavam dentro do pacote: eles vêm junto.
init_edm_dir <- function(){
  dir.create(exams_dir, recursive=TRUE, showWarnings=FALSE)
  if(!dir.exists(qbank_dir)) file.copy('../../questionbank', edm_dir, recursive=TRUE)
  if(!dir.exists(sup_dir)) file.copy('../../sup', edm_dir, recursive=TRUE)
  if(!file.exists(who_file)){
    legacy_who <- c('../../aux_files/.who.txt', file.path(edm_dir,'aux_files','.who.txt'))
    legacy_who <- legacy_who[file.exists(legacy_who)]
    if(length(legacy_who) > 0) file.copy(legacy_who[1], who_file)
  }
}
init_edm_dir()

#++++++++++++++ Bancos de questões ++++++++++++++#
# Os bancos são lidos diretamente das pastas questionbank/<país>/<SIGLA>.
# O nome do professor fica no arquivo owner.txt dentro da pasta do banco.

write_bank_owner <- function(path, name){
  con <- file(file.path(path,'owner.txt'), encoding='UTF-8')
  on.exit(close(con))
  writeLines(name, con)
}

# Versões <= 1.1-1 guardavam o nome do professor apenas nos widgets gerados.
# Procura na pasta do app, em ~/EDM/aux_files (caso o usuário tenha copiado a pasta aux_files antiga
# para lá) e na versão antiga ainda instalada no R (quando a nova roda a partir do código-fonte).
legacy_widget_files <- function(){
  installed <- find.package("EDM", quiet = TRUE)
  unique(c('../../aux_files/widgets/current/widgets.r',
           file.path(edm_dir,'aux_files','widgets','current','widgets.r'),
           if(length(installed)) file.path(installed,'aux_files','widgets','current','widgets.r')))
}
legacy_owners <- function(file = legacy_widget_files()){
  file <- file[file.exists(file)]
  owners <- character(0)
  for(f in file){
    txt <- paste(readLines(f, warn=FALSE, encoding='UTF-8'), collapse='\n')
    m <- regmatches(txt, gregexpr("checkboxInput\\('checkquestion[a-z0-9]+',\\s*label='[^']*'", txt))[[1]]
    found <- setNames(sub(".*label='([^']*)'", "\\1", m),
                      toupper(sub("checkboxInput\\('checkquestion([a-z0-9]+)'.*", "\\1", m)))
    owners <- c(owners, found[!names(found) %in% names(owners)])#o primeiro arquivo que tem o nome vence
  }
  owners
}

list_banks <- function(path=qbank_dir){
  paths <- unlist(lapply(list.dirss(path, full.names=TRUE), list.dirss, full.names=TRUE))
  sigla <- basename(paths)
  legacy <- legacy_owners()
  owner <- vapply(seq_along(paths), function(i){
    f <- file.path(paths[i],'owner.txt')
    if(file.exists(f)){
      name <- readLines(f, n=1, warn=FALSE, encoding='UTF-8')[1]
      if(!is.na(name) && nchar(name) > 0) return(name)
    }
    if(sigla[i] %in% names(legacy)){
      write_bank_owner(paths[i], legacy[[sigla[i]]])#migrando o nome para o owner.txt
      return(legacy[[sigla[i]]])
    }
    sigla[i]
  }, character(1))
  data.frame(country = basename(dirname(paths)),
             sigla   = sigla,
             id      = tolower(sigla),
             owner   = owner,
             path    = paths,
             stringsAsFactors = FALSE)
}

# Converte os arquivos para UTF-8 (antes repetido em server_final_questions.r e server_visualize_questions.r)
to_utf8 <- function(que){
  enc <- sapply(que,
   function(x) readr::guess_encoding(x,n_max=1000)$encoding[1])

  mapply(function(x,y) {
   aux1 <- iconv(readLines(x),
    from=y,
    to="UTF-8")
   aux2 <- file(x,
    encoding="UTF-8")
   writeLines(aux1,
    aux2)
   close(aux2)
   },
   que,
   enc)
  as.vector(que)
}

#++++++++++++++ Idiomas ++++++++++++++#
# Todos os textos da interface ficam em inst/lang/translation.csv: uma linha por texto
# (coluna key) e uma coluna por idioma (br, en, ...). Para um idioma novo basta acrescentar
# uma coluna (ex.: es); o que ficar vazio aparece em inglês. Ver inst/lang/README.md.
read_translation <- function(file){
 x <- utils::read.csv(file, fileEncoding = "UTF-8-BOM", colClasses = "character",
  na.strings = character(0), check.names = FALSE)
 x <- x[nzchar(x$key), , drop = FALSE]
 rownames(x) <- x$key
 x[setdiff(names(x), "key")]
}
translation <- read_translation("../../lang/translation.csv")
languages <- names(translation)

# Texto da chave no idioma lang (vazio -> inglês; chave desconhecida -> a própria chave).
# {1}, {2}, ... são trocados pelos argumentos seguintes.
# A tabela fica guardada na própria função: o código das questões (.Rnw) roda no ambiente
# global e poderia sobrescrever a variável translation enquanto a prova é gerada.
txt <- local({
 tab <- translation
 function(key, lang = "en", ...){
  if(is.null(lang) || !lang %in% names(tab)) lang <- "en"
  out <- vapply(key, function(k){
   if(!k %in% rownames(tab)) return(k)
   v <- tab[k, lang]
   if(!nzchar(v)) v <- tab[k, "en"]
   v
  }, "", USE.NAMES = FALSE)
  args <- list(...)
  for(i in seq_along(args)) out <- gsub(paste0("{", i, "}"), paste(args[[i]], collapse = ", "), out, fixed = TRUE)
  out
 }
})

# Arquivo de ajuda no idioma (ex.: tutorial_br.md); sem tradução, usa o inglês
lang_file <- function(name, lang){
 f <- file.path("../../aux_files/other", paste0(name, "_", lang, ".md"))
 if(file.exists(f)) f else file.path("../../aux_files/other", paste0(name, "_en.md"))
}

# Idioma da interface. A página é montada já no idioma escolhido (sem rótulos reativos);
# trocar de idioma recarrega a página com ?lang=xx. Ordem: ?lang=, a última escolha
# (gravada em EDM/language.txt), o idioma do navegador e, por fim, inglês.
or_default <- function(x, default) if(is.null(x)) default else x
lang_pref_file <- file.path(edm_dir, "language.txt")
pick_lang <- function(req){
 q <- shiny::parseQueryString(or_default(req$QUERY_STRING, ""))
 if(isTRUE(q$lang %in% languages)) return(q$lang)
 saved <- if(file.exists(lang_pref_file)) readLines(lang_pref_file, n = 1, warn = FALSE) else ""
 if(isTRUE(saved %in% languages)) return(saved)
 # Accept-Language: "pt-BR,pt;q=0.9,en;q=0.8" -> pt, en; compara com o início de _html de cada idioma
 browser <- tolower(substr(trimws(strsplit(or_default(req$HTTP_ACCEPT_LANGUAGE, ""), ",")[[1]]), 1, 2))
 html <- tolower(substr(vapply(languages, function(l) txt("_html", l), ""), 1, 2))
 hit <- languages[match(browser, html)]
 hit <- hit[!is.na(hit)]
 if(length(hit)) hit[1] else "en"
}
save_lang <- function(lang){
 if(isTRUE(lang %in% languages)) try(writeLines(lang, lang_pref_file), silent = TRUE)
}

source("offline.r", local = TRUE, encoding = "UTF-8")#prova offline (HTML autônomo)
source("diagnostico.r", local = TRUE, encoding = "UTF-8")#mensagens de erro ao gerar provas
