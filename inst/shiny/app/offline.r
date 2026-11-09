#++++++++++++++ Prova offline (HTML autônomo) ++++++++++++++#
# Gera um arquivo .html por versão da prova, que o aluno faz sem internet:
# questões e figuras embutidas, fórmulas em MathML, respostas salvas no navegador,
# nota na hora ao CONCLUIR e um código de verificação (texto e QR Code).
# O gabarito vai junto, ofuscado, para a nota imediata; a nota oficial deve ser
# recorrigida pelo professor com o arquivo <nome>_gabarito_<id>.json, que NÃO vai para o aluno.

offline_template_dir <- normalizePath('../../template/offline', winslash='/')

# questão discursiva: string sem resposta fixa ("nil" nos exemplos do exams, "Aberta" no gerador do EDM)
offline_is_essay <- function(m){
 identical(m$stringtype, "essay") ||
  (m$type == "string" && trimws(gsub('"', '', as.character(m$solution)[1])) %in% c("", "nil", "Aberta"))
}

# chave de correção de uma parte (ou da questão inteira, se não for cloze)
offline_key <- function(type, solution, tol){
 switch(type,
  schoice = list(t = "s", c = which(as.logical(solution))[1] - 1L),
  mchoice = list(t = "m", c = as.list(as.logical(solution))),
  num     = list(t = "n", c = as.numeric(solution)[1], tol = if(length(tol) == 0 || is.na(tol)) 0 else as.numeric(tol)),
  string  = list(t = "t", c = as.character(solution)[1]),
  stop("tipo de questão não suportado na prova offline: ", type))
}

offline_question <- function(q){
 m <- q$metainfo
 html <- enc2utf8(paste(q$question, collapse = "\n"))
 items <- enc2utf8(as.character(q$questionlist))
 points <- if(is.null(m$points) || all(is.na(m$points))) 1 else sum(m$points, na.rm = TRUE)

 if(m$type %in% c("schoice", "mchoice")){
  return(list(public = list(type = m$type, html = html, items = as.list(items), points = points),
   key = offline_key(m$type, m$solution)))
 }
 if(m$type == "string" && offline_is_essay(m)){
  return(list(public = list(type = "essay", html = html, points = points), key = list(t = "e")))
 }
 if(m$type %in% c("num", "string")){
  return(list(public = list(type = m$type, html = html, points = points),
   key = offline_key(m$type, m$solution, m$tolerance)))
 }
 if(m$type == "cloze"){
  # campos ##ANSWERi## no enunciado viram lacunas; senão cada parte usa itens da answerlist
  tags <- gregexpr("##ANSWER[0-9]+##", html)[[1]]
  has_tags <- tags[1] > 0
  html <- gsub("##ANSWER[0-9]+##", '<span class="edm-blank"></span>', html)
  pos <- 0
  parts <- keys <- list()
  for(j in seq_along(m$clozetype)){
   type <- m$clozetype[j]
   sol <- m$solution[[j]]
   if(type %in% c("schoice", "mchoice")){
    k <- length(sol)
    parts[[j]] <- list(type = type, items = as.list(items[pos + seq_len(k)]))
    pos <- pos + k
   } else {
    parts[[j]] <- list(type = type, label = if(!has_tags && pos < length(items)) items[pos + 1] else NULL)
    pos <- pos + 1
   }
   keys[[j]] <- offline_key(type, sol, m$tolerance[j])
  }
  return(list(public = list(type = "cloze", html = html, parts = parts, points = points),
   key = list(t = "c", p = keys)))
 }
 stop("tipo de questão não suportado na prova offline: ", m$type)
}

# gabarito ofuscado (XOR com "id:versão" + base64); o JavaScript da prova faz o inverso
offline_obfuscate <- function(key, id, version){
 b <- charToRaw(enc2utf8(as.character(jsonlite::toJSON(key, auto_unbox = TRUE, digits = NA, null = "null"))))
 mask <- charToRaw(paste0(id, ":", version))
 x <- as.raw(bitwXor(as.integer(b), as.integer(mask[(seq_along(b) - 1L) %% length(mask) + 1L])))
 jsonlite::base64_enc(x)
}

offline_fill <- function(template, values){
 for(nm in names(values)){
  parts <- strsplit(template, paste0("{{", nm, "}}"), fixed = TRUE)[[1]]
  template <- paste(parts, collapse = values[[nm]])#paste é literal: não interpreta barras invertidas
 }
 template
}

read_utf8 <- function(file) paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
html_escape <- function(x) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)

exams2offline <- function(file, n = 1, dir, name = "prova", header = list(), lang = "br", encoding = "UTF-8"){
 exm <- exams::xexams(file, n = n,
  driver = list(sweave = list(quiet = TRUE, encoding = encoding, png = TRUE, pdf = FALSE),
   read = NULL,
   transform = exams::make_exercise_transform_html(converter = "ttm", base64 = TRUE),
   write = NULL),
  dir = tempfile("edm_offline"), encoding = encoding)

 id <- paste(sample(c(0:9, letters[1:6]), 10, replace = TRUE), collapse = "")
 tpl <- read_utf8(file.path(offline_template_dir, "prova.html"))
 css <- read_utf8(file.path(offline_template_dir, "offline.css"))
 js  <- read_utf8(file.path(offline_template_dir, "offline.js"))
 qr  <- read_utf8(file.path(offline_template_dir, "qrcode.js"))
 title <- if(is.null(header$title) || !nzchar(header$title)) "Prova" else header$title

 dir.create(dir, recursive = TRUE, showWarnings = FALSE)
 files <- character(0)
 versions <- list()
 for(i in seq_along(exm)){
  qs <- unname(lapply(exm[[i]], offline_question))#sem nomes: vira lista (array) no JSON
  keys <- lapply(qs, `[[`, "key")
  exam <- c(list(id = id, version = i, title = title), header[setdiff(names(header), "title")])
  data <- list(lang = lang, exam = exam, questions = lapply(qs, `[[`, "public"), key = offline_obfuscate(keys, id, i))
  json <- as.character(jsonlite::toJSON(data, auto_unbox = TRUE, digits = NA, null = "null"))
  json <- gsub("</", "<\\/", json, fixed = TRUE)#não fechar o <script> antes da hora
  html <- offline_fill(tpl, list(LANG = if(lang == "br") "pt-BR" else "en", TITLE = html_escape(title),
   CSS = css, QRCODE = qr, JS = js, DATA = json))
  out <- file.path(dir, paste0(name, i, ".html"))
  con <- file(out, "wb"); writeBin(charToRaw(enc2utf8(html)), con); close(con)
  files <- c(files, out)
  versions[[i]] <- list(version = i,
   questions = lapply(seq_along(exm[[i]]), function(j)
    list(file = exm[[i]][[j]]$metainfo$file, points = qs[[j]]$public$points, key = keys[[j]])))
 }

 gab <- file.path(dir, paste0(name, "_gabarito_", id, ".json"))
 writeLines(as.character(jsonlite::toJSON(list(edm = "offline-1", id = id, created = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
  header = c(list(title = title), header[setdiff(names(header), "title")]), versions = versions),
  auto_unbox = TRUE, digits = NA, null = "null", pretty = TRUE)), gab, useBytes = TRUE)
 invisible(list(id = id, files = files, key_file = gab))
}

# FNV-1a de 32 bits, igual ao fnv1a() do offline.js. O texto é base64url (só ASCII).
# A multiplicação por 16777619 = 2^24 + 403 é feita em partes para ficar exata em double.
offline_fnv1a <- function(s){
 h <- 2166136261
 for(ch in utf8ToInt(s)){
  low <- h %% 256
  h <- h - low + bitwXor(as.integer(low), ch)
  h <- ((h %% 256) * 2^24 + h * 403) %% 2^32
 }
 sprintf("%04x%04x", as.integer(h %/% 65536), as.integer(h %% 65536))
}

# Lê um código de verificação "EDM1.<base64url>.<checksum>" gerado pela prova
offline_decode <- function(code){
 code <- gsub("\\s+", "", code)
 p <- strsplit(code, ".", fixed = TRUE)[[1]]
 if(length(p) != 3 || p[1] != "EDM1") stop("código inválido")
 if(offline_fnv1a(p[2]) != p[3]) stop("código corrompido (dígito verificador não confere)")
 b64 <- chartr("-_", "+/", p[2])
 b64 <- paste0(b64, strrep("=", (4 - nchar(b64) %% 4) %% 4))
 json <- rawToChar(jsonlite::base64_dec(b64))
 Encoding(json) <- "UTF-8"
 jsonlite::fromJSON(json, simplifyVector = FALSE)
}

#++++++++++++++ Correção pelo professor ++++++++++++++#
# As funções abaixo repetem as regras de correção do offline.js (score, isBlank, toNumber,
# normText). Se uma mudar, a outra tem que mudar junto, senão a nota recalculada não bate
# com a nota que o aluno viu.

# códigos de verificação encontrados num texto qualquer (colado, .txt, CSV de leitor de QR)
offline_find_codes <- function(text){
 unlist(regmatches(text, gregexpr("EDM1\\.[A-Za-z0-9_-]+\\.[0-9a-f]{8}", text)))
}

offline_number <- function(x){
 if(is.null(x)) return(NA_real_)
 x <- gsub("\\s+", "", as.character(x)[1])
 if(!nzchar(x)) return(NA_real_)
 if(grepl(",", x, fixed = TRUE)) x <- sub(",", ".", gsub(".", "", x, fixed = TRUE), fixed = TRUE)
 if(!grepl("^[-+]?([0-9]+\\.?[0-9]*|\\.[0-9]+)([eE][-+]?[0-9]+)?$", x)) return(NA_real_)
 as.numeric(x)
}
offline_text <- function(x) tolower(gsub("\\s+", " ", trimws(if(is.null(x)) "" else as.character(x)[1])))

offline_part <- function(a, j) if(is.null(a) || length(a) < j) NULL else a[[j]]

offline_blank <- function(k, a){
 if(is.null(a)) return(TRUE)
 switch(k$t,
  s = !is.numeric(a),
  m = !any(vapply(a, isTRUE, logical(1))),
  c = all(vapply(seq_along(k$p), function(j) offline_blank(k$p[[j]], offline_part(a, j)), logical(1))),
  !nzchar(trimws(as.character(a)[1])))
}

# fração da questão (0 a 1); NA para discursiva
offline_score <- function(k, a){
 if(k$t == "e") return(NA_real_)
 if(offline_blank(k, a)) return(0)
 switch(k$t,
  s = as.numeric(a == k$c),
  m = {
   key <- vapply(k$c, isTRUE, logical(1))
   ans <- vapply(seq_along(key), function(i) isTRUE(offline_part(a, i)), logical(1))
   ntrue <- sum(key)
   if(ntrue == 0) as.numeric(!any(ans)) else max(0, (sum(ans & key) - sum(ans & !key)) / ntrue)
  },
  n = { v <- offline_number(a); as.numeric(!is.na(v) && abs(v - k$c) <= k$tol + 1e-9) },
  t = as.numeric(offline_text(a) == offline_text(k$c)),
  c = mean(vapply(seq_along(k$p), function(j){
   s <- offline_score(k$p[[j]], offline_part(a, j)); if(is.na(s)) 0 else s }, numeric(1))),
  0)
}

# gabaritos (*_gabarito_<id>.json) indexados pelo id da prova
offline_load_keys <- function(files){
 keys <- list()
 for(f in files){
  g <- tryCatch(jsonlite::fromJSON(f, simplifyVector = FALSE), error = function(e) NULL)
  if(!is.null(g$id) && identical(g$edm, "offline-1")) keys[[g$id]] <- g
 }
 keys
}

# Resposta do aluno e resposta esperada em forma legível, para a tabela de conferência
offline_letters <- function(flags) {
 l <- letters[which(vapply(flags, isTRUE, logical(1)))]#which(): índice lógico seria reciclado nas 26 letras
 if(length(l) == 0) "" else paste0(l, ")", collapse = ", ")
}
offline_show_number <- function(x, lang_br) format(x, decimal.mark = if(lang_br) "," else ".", trim = TRUE, drop0trailing = TRUE)
offline_show_answer <- function(k, a, lang_br = TRUE){
 if(is.null(a)) return("")
 switch(k$t,
  s = if(is.numeric(a)) paste0(letters[a + 1], ")") else "",
  m = offline_letters(a),
  as.character(a)[1])
}
offline_show_expected <- function(k, lang_br = TRUE){
 switch(k$t,
  s = paste0(letters[k$c + 1], ")"),
  m = { e <- offline_letters(k$c); if(nzchar(e)) e else if(lang_br) "(nenhuma)" else "(none)" },
  n = paste0(offline_show_number(k$c, lang_br), if(k$tol > 0) paste0(" (± ", offline_show_number(k$tol, lang_br), ")") else ""),
  e = if(lang_br) "(discursiva)" else "(essay)",
  as.character(k$c))
}

# "2 min 5 s" a partir de segundos
offline_duration <- function(sec){
 sec <- round(as.numeric(sec))
 if(is.na(sec)) return("")
 if(sec >= 60) paste0(sec %/% 60, " min ", sec %% 60, " s") else paste0(sec, " s")
}

# Chave de uma nota dada pelo professor dentro de uma prova: "matrícula|versão|questão" (ex.: "123|1|7a")
offline_manual_key <- function(matricula, versao, questao) paste(matricula, versao, questao, sep = "|")

# Notas do professor (discursivas e ajustes de texto curto), uma lista por prova:
# manual[["<id da prova>"]] = c("<matrícula|versão|questão>" = fração de 0 a 1, ...)
offline_manual_file <- function(dir, id) file.path(dir, paste0("correcao_", id, ".json"))
offline_load_manual <- function(dir, ids){
 out <- list()
 for(id in unique(ids)){
  f <- offline_manual_file(dir, id)
  if(file.exists(f)){
   v <- tryCatch(unlist(jsonlite::fromJSON(f, simplifyVector = FALSE)), error = function(e) NULL)
   if(length(v)) out[[id]] <- vapply(v, as.numeric, numeric(1))
  }
 }
 out
}
offline_save_manual <- function(dir, id, values){
 writeLines(as.character(jsonlite::toJSON(as.list(values), auto_unbox = TRUE, digits = NA, pretty = TRUE)),
  offline_manual_file(dir, id), useBytes = TRUE)
}

# Corrige os códigos com os gabaritos. Devolve a tabela de notas e a de respostas em texto
# (para o professor conferir as respostas abertas e as de texto curto).
# manual: notas do professor (ver offline_load_manual); substituem a correção automática
# das respostas de texto e dão nota às discursivas.
offline_grade <- function(codes, keys, lang_br = TRUE, manual = list()){
 L <- function(pt, en) if(lang_br) pt else en
 codes <- unique(codes)#o mesmo QR lido duas vezes conta uma vez
 rows <- list(); texts <- list()
 for(code in codes){
  x <- tryCatch(offline_decode(code), error = function(e) e)
  if(inherits(x, "error")){
   rows[[length(rows) + 1]] <- list(nome = "", matricula = "", prova = "", versao = NA, concluida = "",
    nota = NA, nota_tela = NA, questoes = list(), situacao = L("código inválido ou incompleto", "invalid or incomplete code"))
   next
  }
  g <- keys[[x$e]]
  ver <- if(is.null(g)) NULL else Filter(function(v) identical(as.integer(v$version), as.integer(x$v)), g$versions)
  base <- list(nome = as.character(x$n), matricula = as.character(x$m), prova = x$e, versao = as.integer(x$v),
   concluida = if(is.null(x$d)) "" else format(as.POSIXct(x$d, format = "%Y-%m-%dT%H:%M:%OS", tz = "UTC"), tz = "", "%d/%m/%Y %H:%M"),
   nota_tela = as.numeric(x$s),
   # registro de saídas da prova: [saídas, segundos fora, reaberturas] (códigos antigos não têm)
   log = if(is.null(x$x)) NULL else as.numeric(unlist(x$x)))
  if(length(ver) == 0){
   rows[[length(rows) + 1]] <- c(base, list(nota = NA, questoes = list(),
    situacao = if(is.null(g)) L(paste0("gabarito da prova ", x$e, " não encontrado"), paste0("answer key for exam ", x$e, " not found"))
     else L(paste0("versão ", x$v, " não existe no gabarito"), paste0("version ", x$v, " not in the answer key"))))
   next
  }
  qs <- ver[[1]]$questions
  man <- manual[[x$e]]
  get_manual <- function(q){
   v <- if(is.null(man)) NA else man[offline_manual_key(base$matricula, base$versao, q)]
   if(length(v) == 0) NA_real_ else unname(as.numeric(v))
  }
  # earned/total: com as notas do professor; auto: só a correção automática (é o que o aluno viu na tela)
  earned <- 0; total <- 0; earned_auto <- 0; total_auto <- 0; pending <- 0; per <- list()
  for(i in seq_along(qs)){
   k <- qs[[i]]$key; a <- offline_part(x$a, i); pts <- as.numeric(qs[[i]]$points)
   f_auto <- offline_score(k, a)
   # a nota do professor substitui a automática da questão ou, nas questões cloze, da lacuna
   if(k$t == "c"){
    f <- mean(vapply(seq_along(k$p), function(j){
     s <- offline_score(k$p[[j]], offline_part(a, j)); if(is.na(s)) s <- 0
     m <- get_manual(paste0(i, letters[j]))
     if(is.na(m)) s else m }, numeric(1)))
   } else {
    m <- get_manual(as.character(i))
    f <- if(is.na(m)) f_auto else m
   }
   per[[i]] <- f
   if(!is.na(f_auto)){ earned_auto <- earned_auto + f_auto * pts; total_auto <- total_auto + pts }
   if(!is.na(f)){ earned <- earned + f * pts; total <- total + pts } else pending <- pending + 1
   # uma linha por questão (ou por lacuna, nas cloze) para o professor conferir e ajustar
   parts <- if(k$t == "c") k$p else list(k)
   for(j in seq_along(parts)){
    pk <- parts[[j]]
    pa <- if(k$t == "c") offline_part(a, j) else a
    q <- if(k$t == "c") paste0(i, letters[j]) else as.character(i)
    texts[[length(texts) + 1]] <- list(nome = base$nome, matricula = base$matricula, versao = base$versao,
     questao = q,
     resposta = offline_show_answer(pk, pa, lang_br),
     esperada = offline_show_expected(pk, lang_br),
     automatica = if(pk$t == "e") NA else offline_score(pk, pa),
     professor = get_manual(q),
     prova = base$prova, chave = offline_manual_key(base$matricula, base$versao, q))
   }
  }
  nota <- if(total > 0) round(10 * earned / total, 2) else NA
  nota_auto <- if(total_auto > 0) round(10 * earned_auto / total_auto, 2) else NA
  rows[[length(rows) + 1]] <- c(base, list(nota = nota, nota_auto = nota_auto, pendentes = pending, questoes = per, situacao = ""))
 }

 # situações que pedem atenção do professor
 for(r in seq_along(rows)){
  w <- rows[[r]]$situacao
  # compara com a correção automática: os ajustes do professor não contam como diferença
  if(!nzchar(w) && !is.null(rows[[r]]$nota_auto) && !is.na(rows[[r]]$nota_auto) && !is.na(rows[[r]]$nota_tela) && abs(rows[[r]]$nota_auto - rows[[r]]$nota_tela) > 0.011)
   w <- L("nota da tela diferente da recalculada (verificar)", "on-screen grade differs from recomputed grade (check)")
  rows[[r]]$situacao <- w
 }
 for(r in seq_along(rows)){
  lg <- rows[[r]]$log
  if(length(lg) == 3 && lg[1] > 0){
   msg <- L(paste0("saiu da prova ", lg[1], " vez(es)", if(lg[3] > 0) paste0(" (fechou e reabriu ", lg[3], ")") else "", ", ", offline_duration(lg[2]), " fora"),
    paste0("left the exam ", lg[1], " time(s)", if(lg[3] > 0) paste0(" (closed and reopened ", lg[3], ")") else "", ", ", offline_duration(lg[2]), " away"))
   rows[[r]]$situacao <- paste(c(rows[[r]]$situacao[nzchar(rows[[r]]$situacao)], msg), collapse = "; ")
  }
 }
 ids <- vapply(rows, function(r) paste(r$prova, r$matricula), character(1))
 dup <- ids %in% ids[duplicated(ids)] & vapply(rows, function(r) nzchar(r$matricula), logical(1))
 for(r in which(dup)) rows[[r]]$situacao <- paste(c(rows[[r]]$situacao[nzchar(rows[[r]]$situacao)],
  L("matrícula com mais de um código", "student ID with more than one code")), collapse = "; ")

 nq <- max(0, vapply(rows, function(r) length(r$questoes), integer(1)))
 tab <- data.frame(
  Nome = vapply(rows, `[[`, "", "nome"),
  Matricula = vapply(rows, `[[`, "", "matricula"),
  Versao = vapply(rows, function(r) as.integer(r$versao), integer(1)),
  Concluida = vapply(rows, `[[`, "", "concluida"),
  Nota = vapply(rows, function(r) as.numeric(r$nota), numeric(1)),
  Nota_tela = vapply(rows, function(r) as.numeric(r$nota_tela), numeric(1)),
  Pendentes = vapply(rows, function(r) as.integer(if(is.null(r$pendentes)) NA else r$pendentes), integer(1)),
  Saidas = vapply(rows, function(r) if(length(r$log) == 3) as.integer(r$log[1]) else NA_integer_, integer(1)),
  Tempo_fora = vapply(rows, function(r) if(length(r$log) == 3) offline_duration(r$log[2]) else "", character(1)),
  stringsAsFactors = FALSE)
 for(i in seq_len(nq)){
  tab[[paste0("Q", i)]] <- vapply(rows, function(r){
   f <- offline_part(r$questoes, i)
   if(is.null(f)) "" else if(is.na(f)) "D" else format(round(f, 2), nsmall = 0, decimal.mark = if(lang_br) "," else ".")
  }, character(1))
 }
 tab$Situacao <- vapply(rows, `[[`, "", "situacao")
 names(tab)[c(2, 3, 4, 6, 7, 8, 9, ncol(tab))] <- if(lang_br) c("Matrícula", "Versão", "Concluída em", "Nota na tela", "Discursivas pendentes", "Saídas", "Tempo fora", "Situação")
  else c("Student ID", "Version", "Finished at", "On-screen grade", "Pending essays", "Exits", "Time away", "Status")
 if(!lang_br) names(tab)[c(1, 5)] <- c("Name", "Grade")

 txt <- if(length(texts) == 0) data.frame() else data.frame(
  Nome = vapply(texts, `[[`, "", "nome"),
  Matricula = vapply(texts, `[[`, "", "matricula"),
  Versao = vapply(texts, `[[`, 0L, "versao"),
  Questao = vapply(texts, `[[`, "", "questao"),
  Resposta = vapply(texts, `[[`, "", "resposta"),
  Esperada = vapply(texts, `[[`, "", "esperada"),
  Automatica = vapply(texts, function(t) as.numeric(t$automatica), numeric(1)),
  Professor = vapply(texts, function(t) as.numeric(t$professor), numeric(1)),
  stringsAsFactors = FALSE)
 if(nrow(txt) > 0) names(txt) <- if(lang_br) c("Nome", "Matrícula", "Versão", "Questão", "Resposta do aluno", "Resposta esperada", "Pontuação automática", "Nota do professor")
  else c("Name", "Student ID", "Version", "Question", "Student answer", "Expected answer", "Automatic score", "Teacher's grade")
 # prova e chave de cada linha de texto, para gravar a nota que o professor digitar
 text_keys <- data.frame(prova = vapply(texts, function(t) as.character(t$prova), character(1)),
  chave = vapply(texts, function(t) as.character(t$chave), character(1)), stringsAsFactors = FALSE)
 list(grades = tab, texts = txt, text_keys = text_keys, n_codes = length(codes))
}

# CSV para o Excel em português (separador ";", vírgula decimal, UTF-8 com BOM para os acentos)
write_csv_excel <- function(x, file, lang_br = TRUE){
 txt <- if(lang_br) capture.output(utils::write.csv2(x, row.names = FALSE, na = ""))
  else capture.output(utils::write.csv(x, row.names = FALSE, na = ""))
 con <- file(file, "wb"); on.exit(close(con))
 writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw(enc2utf8(paste(txt, collapse = "\r\n")))), con)
}
