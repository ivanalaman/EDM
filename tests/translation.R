## Consistência de inst/lang/translation.csv com o código do aplicativo
lang <- system.file("lang", "translation.csv", package = "EDM")
app <- system.file("shiny", "app", package = "EDM")
js <- system.file("template", "offline", "offline.js", package = "EDM")
stopifnot(nzchar(lang), nzchar(app), nzchar(js))

tr <- utils::read.csv(lang, fileEncoding = "UTF-8-BOM", colClasses = "character",
                      na.strings = character(0), check.names = FALSE)
fail <- character(0)
check <- function(cond, msg) if(!all(cond)) fail <<- c(fail, msg)

check(names(tr)[1] == "key" && all(c("br", "en") %in% names(tr)), "columns must be key, br, en, ...")
check(!anyDuplicated(tr$key), paste("duplicated keys:", paste(tr$key[duplicated(tr$key)], collapse = ", ")))
for(l in c("br", "en")){
  empty <- tr$key[!nzchar(tr[[l]])]
  check(length(empty) == 0, paste0("empty '", l, "': ", paste(empty, collapse = ", ")))
}

## {1}, {2}, ... iguais em todos os idiomas preenchidos
ph <- function(x) paste(sort(unique(regmatches(x, gregexpr("\\{[0-9]+\\}", x))[[1]])), collapse = "")
for(l in setdiff(names(tr), "key")){
  bad <- tr$key[nzchar(tr[[l]]) & mapply(function(a, b) ph(a) != ph(b), tr[[l]], tr$en)]
  check(length(bad) == 0, paste0("placeholders differ from 'en' in '", l, "': ", paste(bad, collapse = ", ")))
}

## chaves usadas no código: tr("x"), txt("x", ...), L("x"), msg_path(p, "x"), check_filled(v, "x")
code <- unlist(lapply(list.files(app, pattern = "\\.r$", full.names = TRUE), readLines, warn = FALSE, encoding = "UTF-8"))
code <- sub("^\\s*#.*", "", code)#linhas comentadas não contam
pat <- c('\\b(?:tr|txt|L)\\(\\s*"([^"]+)"', 'msg_path\\([^,]+,\\s*"([^"]+)"', 'check_filled\\(.*?,\\s*"([^"]+)"\\)')
used <- unique(unlist(lapply(pat, function(p){
  m <- regmatches(code, gregexpr(p, code, perl = TRUE))
  sub(p, "\\1", unlist(m), perl = TRUE)
})))
used <- c(used, unlist(regmatches(code, gregexpr('"col_[a-z]+"', code))))
used <- unique(gsub('"', "", used))
missing <- setdiff(used, tr$key)
check(length(missing) == 0, paste("keys used in the app but missing in translation.csv:", paste(missing, collapse = ", ")))

## textos da prova offline: T.xxx no JavaScript -> js_xxx no CSV
jt <- unique(sub("^T\\.", "js_", unlist(regmatches(readLines(js, warn = FALSE), gregexpr("\\bT\\.[a-z_]+", readLines(js, warn = FALSE))))))
check(length(setdiff(jt, tr$key)) == 0, paste("offline exam texts missing:", paste(setdiff(jt, tr$key), collapse = ", ")))

if(length(fail)) stop(paste(c("translation.csv:", fail), collapse = "\n  "))
cat("translation.csv OK:", nrow(tr), "keys,", ncol(tr) - 1, "languages,", length(used), "keys used in the app\n")
