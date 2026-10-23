startEDM <- function(dir = getOption("EDM.dir", file.path(path.expand("~"), "EDM"))) {
  appDir <- system.file("shiny", "app", package = "EDM")
  if (appDir == "") {
    stop("Could not find example directory. Try re-installing `EDM`.", call. = FALSE)
  }

  # pasta onde ficam os bancos de questões, os cabeçalhos e as provas geradas
  op <- options(EDM.dir = dir)
  on.exit(options(op))

  shiny::runApp(appDir, display.mode = "normal")
}
