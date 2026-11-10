tabPanel(icon("home"),
 #uiOutput("ini"),
  h1(uiOutput("sigla"), 
  span(uiOutput("titulo"), 
   style = "font-weight: 300"), 
  style = "font-family: 'Source Sans Pro';
  color: #fff; text-align: center;
  background-image: url('backg.jpg');
  padding: 20px"),
  br(),
  span(uiOutput("saudacao"),
   style="font-size: 100px; text-align: center; color:blue; font-family: SunSans-Regular, Helvetica, Geneva"),
  # um botão por coluna de idioma em translation.csv; a figura www/<idioma>.png é opcional
  div(id="language", class="form-group shiny-input-radiogroup shiny-input-container shiny-input-container-inline",
   style="text-align: center;",
   div(class="shiny-options-group",
    lapply(languages, function(l){
     tags$label(class="radio-inline",
      tags$input(type="radio", name="language", value=l, checked=if(l == "en") "checked"),
      if(file.exists(file.path("www", paste0(l, ".png")))) img(src=paste0(l, ".png"), height = 100, width = 100, alt = txt("_name", l))
      else span(style="font-size: 30px", txt("_name", l)))
    })))
 )
