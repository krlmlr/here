here::i_am("app.R")
library(here)

sales <- read.csv(here("data", "sales.csv"))

shiny::shinyApp(
  ui = shiny::fluidPage(shiny::tableOutput("sales")),
  server = function(input, output) {
    output$sales <- shiny::renderTable(sales)
  }
)
