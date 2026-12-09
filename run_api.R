# Clear the workspace memory
rm(list = ls())

if (!requireNamespace("plumber", quietly = TRUE)) {
    install.packages("plumber", repos = "https://cloud.r-project.org")
}
if (!requireNamespace("zip", quietly = TRUE)) {
    install.packages("zip", repos = "https://cloud.r-project.org")
}
api <- plumber::plumb("UI.r")
api$run(
    host = Sys.getenv("PLUMBER_HOST", unset = "127.0.0.1"),
    port = as.integer(Sys.getenv("PORT", unset = "8080"))
)
