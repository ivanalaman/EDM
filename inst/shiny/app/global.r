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
with_qbank <- function(expr){
  old <- setwd(qbank_dir)
  on.exit(setwd(old))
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
# Procura no pacote e em ~/EDM/aux_files (caso o usuário tenha copiado a pasta aux_files antiga para lá)
legacy_owners <- function(file=c('../../aux_files/widgets/current/widgets.r',
                                 file.path(edm_dir,'aux_files','widgets','current','widgets.r'))){
  file <- file[file.exists(file)]
  if(length(file) == 0) return(character(0))
  file <- file[1]
  txt <- paste(readLines(file, warn=FALSE, encoding='UTF-8'), collapse='\n')
  m <- regmatches(txt, gregexpr("checkboxInput\\('checkquestion[a-z0-9]+',\\s*label='[^']*'", txt))[[1]]
  setNames(sub(".*label='([^']*)'", "\\1", m),
           toupper(sub("checkboxInput\\('checkquestion([a-z0-9]+)'.*", "\\1", m)))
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

source("offline.r", local = TRUE, encoding = "UTF-8")#prova offline (HTML autônomo)

load("../../aux_files/other/translation.bin")
