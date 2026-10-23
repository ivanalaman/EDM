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

#++++++++++++++ Bancos de questões ++++++++++++++#
# Os bancos são lidos diretamente das pastas questionbank/<país>/<SIGLA>.
# O nome do professor fica no arquivo owner.txt dentro da pasta do banco.

qbank_dir <- '../../questionbank'

write_bank_owner <- function(path, name){
  con <- file(file.path(path,'owner.txt'), encoding='UTF-8')
  on.exit(close(con))
  writeLines(name, con)
}

# Versões <= 1.1-1 guardavam o nome do professor apenas nos widgets gerados
legacy_owners <- function(file='../../aux_files/widgets/current/widgets.r'){
  if(!file.exists(file)) return(character(0))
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

load("../../aux_files/other/translation.bin")
