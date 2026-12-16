#' @title pq_read
#' @description Leser en Parquet-fil inn som data.table.
#' @param path Filsti til Parquet-filen.
#' @param cols Valgfri tegnvektor med kolonner som skal leses.
#'   NULL (default) leser alle kolonner.
#' @return En data.table.
#' @export
pq_read <- function(path, cols = NULL){
  pq_check(path)
  if(is.null(cols)){
    data.table::setDT(arrow::read_parquet(path))
  } else {
    data.table::setDT(arrow::read_parquet(path, col_select = cols))
  }
}

#' @rdname pq_read
#' @export
read_pq <- pq_read

#' @title pq_info
#' @description Henter metadata fra en Parquet-fil uten å lese inn dataene.
#' @param path Filsti til Parquet-filen.
#' @return En liste med filinformasjon og skjema.
#' @export
pq_info <- function(path) {
  pq_check(path)
  
  pq <- arrow::ParquetFileReader$create(path)
  schema <- pq$GetSchema()
  
  list(
    rows = pq$num_rows,
    columns = pq$num_columns,
    row_groups = pq$num_row_groups,
    column_names = schema$names,
    schema = schema,
    metadata = schema$metadata,
    file_size = unname(file.info(path)$size)
  )
}

#' @noRd
pq_check <- function(path){
  if (!requireNamespace("arrow", quietly = TRUE)) {
    stop("Pakken 'arrow' m\u00e5 v\u00e6re installert for \u00e5 bruke denne funksjonen.", call. = FALSE)
  }
  if(!grepl("\\.parquet$", path)) stop("path g\u00e5r ikke til en .parquet-fil")
  if(!file.exists(path)) stop("Filen finnes ikke, eller kan ikke leses")
}

#' @title convert_spss_to_parquet
#' @description Leser en SPSS-fil og lagrer en parquetfil i samme mappe.
#' @param orgpath sti til originalfil
#' @param newname filnavn den nye parquetfilen skal få
#' @export
convert_spss_to_parquet <- function(orgpath, newname){
  if (!requireNamespace("arrow", quietly = TRUE)) {
    stop("Pakken 'arrow' m\u00e5 v\u00e6re installert for \u00e5 bruke denne funksjonen.", call. = FALSE)
  }
  file <-try(foreign::read.spss(file = orgpath, use.value.labels = FALSE, max.value.labels = 0, as.data.frame = T), silent = T)
  if(inherits(file, "try-error")) stop("Error when reading file: ", orgpath)
  data.table::setDT(file)
  
  cols <- names(file)
  empty <- cols == ""
  if(any(empty)){
    cols[empty] <- paste0("C", which(empty))
    data.table::setnames(file, cols)
  }
  
  if(!grepl("\\.parquet$", newname)) newname <- paste0(newname, ".parquet")
  dir <- dirname(orgpath)
  newpath <- file.path(dir, newname)
  arrow::write_parquet(file, newpath)
}