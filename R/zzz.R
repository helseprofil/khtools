.khtools_config_branch <- "main"
.khtools_package_branch <- "main"
.khtools_config_files <- c(khtools = "config-khtools.yml")

.onLoad <- function(libname, pkgname) {
  
  config_load_package_options(config_files = .khtools_config_files,
                              config_branch = .khtools_config_branch,
                              overwrite = TRUE)
  invisible(NULL)
}

.onAttach <- function(libname, pkgname) {
  
  config_check_package_update(package = "khtools", package_branch = .khtools_package_branch)
  packageStartupMessage("khtools version: ", utils::packageVersion("khtools"))
  invisible(NULL)
}
