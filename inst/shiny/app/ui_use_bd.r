tabPanel(uiOutput("utbanco"),                     
 column(3,
  wellPanel(
   helpText(h4(uiOutput("templ1"))), 
   uiOutput("headexamsUI")
   )),
 column(8,
  wellPanel(
   numericInput('numquestion',
    h4(uiOutput("templ8")),
    value=1),
   helpText(h4(uiOutput("esbanqu"))),

   uiOutput("framebd")

   ),

  actionButton("downloadPDF", uiOutput("botpdf"),icon=icon("download")),
  actionButton("downloadXML", uiOutput("botxml"),icon=icon("download")),
  actionButton("downloadOffline", uiOutput("botoffline"),icon=icon("download")),
  downloadButton("downloadQuestions", uiOutput("botzip")) 

  ))
