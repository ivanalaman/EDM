shinyServer(function(input,output,session){           

 options(warn = -1)
 
 #+++++++++++++          File to translate words of app         +++++++++++++++#
 
 source("server_words.r",local = TRUE)$value

 #+++++++++++++       Load the question banks from folders      +++++++++++++++#

 source("server_banks.r",local = TRUE)$value

 #+++++++++++++            File to create the question          +++++++++++++++#
 
 source("server_create_question.r",local = TRUE)$value 

 #+++++++++++++      File to create the interactive question    +++++++++++++++#

 source("server_prog_quizz.r",local=TRUE)$value

 #+++++++++++++       Grading offline exams (codes + key)        +++++++++++++++#

 source("server_correct_offline.r",local=TRUE)$value

 observe({

  shinyjs::toggleState("gerarb", input$yourname!="Achim Zeileis" && toupper(input$text)!="ACZ" && grepl("^[A-Za-z0-9]{3}$",input$text))

 })

 #+++++++++++++            Updating the question bank           +++++++++++++++#

 source("server_update_bd.r",local = TRUE)$value

 #+++++++++++++             Create the question bank            +++++++++++++++#

 source("server_create_bd.r",local = TRUE)$value

 #+++++++++++++           Generating the course/matter          +++++++++++++++#

 source("server_create_course_matter.r",local = TRUE)$value

 #+++++++++++++            Removing the question bank           +++++++++++++++# 
 
 source("server_remove_bd.r",local = TRUE)$value
 
 #+++++++++++++               Preparing the header              +++++++++++++++#            

 source("server_head_question.r",local = TRUE)$value

 #+++++++++++++   Creating the final vector with the questions  +++++++++++++++#
 
 source("server_final_questions.r",local = TRUE)$value


 #+++++++++++++              Gerando os arquivos                +++++++++++++++#

 source("server_generating_files.r",local = TRUE)$value 
 
 #+++++++++++++             Translate update question bank file!              +++++++++++++++#

 output$up_file <- renderUI({
  file <- lang_file("update", input$language)
  html <- markdown::markdownToHTML(file,fragment.only=TRUE)
  Encoding(html) <- 'UTF-8'
  return(HTML(html)) 
 })

 #+++++++++++++             Translate update app file!              +++++++++++++++#

 output$up_appfile <- renderUI({
  file <- lang_file("update_app", input$language)
  html <- markdown::markdownToHTML(file,fragment.only=TRUE)
  Encoding(html) <- 'UTF-8'
  return(HTML(html)) 
 })

 #+++++++++++++             Translate update guide!             +++++++++++++++#

 output$up_guide <- renderUI({
  file <- lang_file("tutorial", input$language)
  html <- markdown::markdownToHTML(file,fragment.only=TRUE)
  Encoding(html) <- 'UTF-8'
  return(HTML(html))
 })

 #+++++++++++++                    Update App                  +++++++++++++++#

 source("server_update_app.r",local=TRUE)$value

 observeEvent(input$closecreatebd,{
  session$reload()
 })
 
 observeEvent(input$closeremovebd,{
 session$reload()
 })

 observeEvent(input$closecreatecc,{
 session$reload()
 })

 observeEvent(input$closecreatecm,{
 session$reload()
 })

 observeEvent(input$closecreatebdup,{
 session$reload()
 })

 #+++++++++++++   Página inicial: botões que abrem cada etapa   +++++++++++++++#
 lapply(c("home", "newbank", "write", "exam", "grade"), function(target){
  observeEvent(input[[paste0("go_", target)]], bslib::nav_select("navbar", target))
 })

 #+++++++++++++   Idioma: a escolha feita no menu (?lang=xx) fica gravada   +++++++++++++++#
 observeEvent(session$clientData$url_search, {
  save_lang(parseQueryString(session$clientData$url_search)$lang)
 }, once = TRUE)

 #+++++++++++++           Fechar o app / recarregar a página        +++++++++++++++#
 observeEvent(input$closeapp, {
  options(warn = 0)
  stopApp()
 })

 observeEvent(input$refreshapp, {
  session$reload()
 })

 #  session$onSessionEnded(function() {
 #   options(warn = 0)
 #   stopApp()
 #  })

 ## Debugin app!!
 #output$teste <- renderPrint({expdf()})#é um character!!
 #output$coco <- renderText({subsubdirs()})  
})
