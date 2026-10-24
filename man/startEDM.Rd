\name{startEDM}
\alias{startEDM}
\title{Launch EDM User Interface}
\usage{
startEDM(dir = getOption("EDM.dir", file.path(path.expand("~"), "EDM")))
}
\arguments{
\item{dir}{Folder where the question banks (\code{questionbank}), the exam
headers (\code{sup}) and the generated exams (\code{provas}) are stored. It is kept outside
the package folder, so reinstalling or updating EDM does not affect it. On
the first run, the default question bank is copied into it.}
}
\value{
Nothing
}
\description{
startEDM() loads interactive user interface built using R shiny.
}
\details{
Start Exame Database Manager.

The default folder is \code{~/EDM} (on Windows, usually the
\code{Documents/EDM} folder). It can also be set with
\code{options(EDM.dir = "...")}.
}
\examples{
\dontrun{
library(shiny)
startEDM()
startEDM(dir = "D:/my_banks/EDM")
}
}
\keyword{startEDM}
