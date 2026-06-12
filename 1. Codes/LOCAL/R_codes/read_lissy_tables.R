# this file reads the tables from LIS and saves them accordingly
read_table_lissy <- function(start_char, end_char, first_col_length, other_col_length, path_file,pivot_long,data_col_name,splits,Data_folder){
# start_char -> what is the start sequence to locate the table in the file
# end_char -> what is the end sequence to locate the table in the file  
# first_col_length -> usually the first column differs from the others in character length. Insert the data here.
# other_col_length -> character length of all other columns
# path_file -> path of the text file to be loaded
# pivot_long -> pivot longer over other dimensions besides the first column (index)?
# data_col_name -> if pivoting longer, what is the name of the new column to be created?
# splits -> if the table is split over multiple "blocks", this needs to be equal to the number of blocks. Otherwise, 1.
  
# load dataset
log_content <- read_lines(file.path(Data_folder, path_file))

start_index <- which(str_detect(log_content, start_char)) + 3 # Adjust "Table Start" as needed
end_index <- which(str_detect(log_content, end_char)) - 1 # Adjust "Table End" as needed
table_lines <- log_content[start_index:end_index]

# --- Handle Stata SMCL line-wrapping --------------------------------------
# When a table is wider than Stata's maximum line width (newer Stata `table`),
# each logical row is wrapped over several physical lines, with continuation
# lines prefixed by "> ". If that marker is present, stitch the continuations
# back onto their parent line (the "> " marker is dropped, no space added, so
# split tokens rejoin exactly). The reconstructed table is then a single
# block, so we override splits to 1. If no marker is present, behaviour is
# unchanged and the supplied `splits` is used as before.
if(any(grepl("^>", table_lines))){
  stitched <- character(0)
  for(ln in table_lines){
    if(grepl("^>", ln)){
      cont <- sub("^> ?", "", ln)                  # drop the "> " continuation marker
      if(length(stitched) == 0){
        stitched <- cont
      } else {
        stitched[length(stitched)] <- paste0(stitched[length(stitched)], cont)
      }
    } else {
      stitched <- c(stitched, ln)
    }
  }
  table_lines <- stitched
  splits <- 1
}

# --- Auto-detect the first-column width -----------------------------------
# The "|" separator sits at a different column in the newer Stata `table,
# stat()` output than in the legacy `contents()` output. Detect it from the
# header rule line ("----+----") and override first_col_length to match, so the
# columns align regardless of which Stata version produced the log. If no such
# rule line is found, the supplied first_col_length is kept (unchanged behaviour).
rule_sep <- table_lines[grepl("^-+\\+-+", table_lines)]
if(length(rule_sep) > 0){
  plus_pos <- regexpr("\\+", rule_sep[1])[1]
  if(plus_pos > 0) first_col_length <- plus_pos
}

#what is the actual length of the table?
length_tab <- length(table_lines)/splits
nrows <- length_tab

# --- Detect column boundaries from the data -------------------------------
# Stata's newer `table, stat()` output uses uneven column widths, so a single
# `other_col_length` can no longer align every column. For a single-block table
# we instead derive the boundaries from the data: a character position is a
# column separator only if it is blank in EVERY data row. This works for both
# the legacy and the new output. Multi-block tables (splits > 1) keep the
# original fixed-width parsing.
spans <- NULL
if(splits == 1){
  is_rule_ln <- function(x){ x2 <- trimws(x); x2 != "" && grepl("^[-+ ]*$", x2) }
  # also feed the column-label header (the line just above the "----+----" rule)
  # into the detection, so columns span the full label width even when every data
  # value is a single character (e.g. an all-zero column).
  hdr_rule_idx <- which(grepl("^-+\\+-+", table_lines))
  label_idx <- if(length(hdr_rule_idx) > 0) hdr_rule_idx[1] - 1 else -1
  keep <- vapply(seq_along(table_lines), function(k){
    if(k == label_idx) return(TRUE)
    x <- table_lines[k]
    first <- trimws(gsub("\\|", "", substr(x, 1, first_col_length)))
    first != "" && !is_rule_ln(x) && !grepl("Age Group", x)   # country/total rows (+ label header)
  }, logical(1))
  data_rows <- table_lines[keep]
  if(length(data_rows) >= 1){
    region <- substring(data_rows, first_col_length + 1)
    m <- max(nchar(region), 0)
    if(m > 0){
      region <- formatC(region, width = m, flag = "-")          # right-pad to width m
      mat <- do.call(rbind, strsplit(region, "", fixed = TRUE))
      sep <- apply(mat, 2, function(col) all(col == " "))        # blank in every data row
      spans <- list(c(1, first_col_length))
      p <- 1
      while(p <= m){
        if(!sep[p]){
          s <- p; while(p <= m && !sep[p]) p <- p + 1
          spans[[length(spans) + 1]] <- c(first_col_length + s, first_col_length + p - 1)
        } else p <- p + 1
      }
    }
  }
}

if(!is.null(spans) && length(spans) >= 2){
  # build the table from the detected column spans
  table <- as.data.frame(matrix(data = NA, nrow = length(table_lines), ncol = length(spans)))
  for(k in seq_along(spans)){
    table[, k] <- substr(table_lines, spans[[k]][1], spans[[k]][2])
  }
} else {
  # fixed-width fallback: multi-block (splits > 1) tables, or detection failure
  table_split <- list()
  ncols = 0
  for(i in 1:splits){
    table_split[[i]] <- table_lines[((i-1)*length_tab+1):(i*length_tab)]
    ncols[i] = ceiling((nchar(table_split[[i]][1])-first_col_length)/other_col_length+1)
  }
  table <- as.data.frame(matrix(data = NA, nrow = nrows, ncol = sum(ncols)))
  index_cols=0
  for(i in 1:splits){
    for( k in 1:ncols[i]){
      index_cols=index_cols+1
      if(k==1){
        char_s = 1
        char_end = first_col_length
      } else {
        char_s = char_end + 1
        char_end = char_end + other_col_length
      }
      for(j in 1:nrows){
        table[j,index_cols] = substr(table_split[[i]][j],char_s,char_end)
      }
    }
  }
}

table %<>% filter(substr(V2,1,2) != "--")

#Check if the header is already in the correct position
if(grepl("Country",table[1,1]) == FALSE){
    table <- table[-1,]
}

#Correctly split the table
del=0
if(splits>1){
  for(i in 2:splits){
    col_del = sum(ncols[1:(i-1)])+1-del
    del=del+1
    table<-table[,-col_del]
  }
}

table[,1] <- substr(table[,1],1,first_col_length-2)
table[,1]<-trimws(table[,1], which = "both")
colnames(table) <- trimws(as.character(unlist(table[1,])), which = "both")
table <- table[-1,]

# check if we have correctly parsed the country header
if(table[1,1]=='Country'){
  colnames(table)[1] <- 'Country'
  table <- table[-1,]
}

table[,2:ncol(table)] <- sapply( table[,2:ncol(table)], gsub, pattern=",",replacement="" )
# blank/missing cells coerce to NA on purpose -> silence the expected "NAs introduced by coercion"
table[,2:ncol(table)] <- suppressWarnings( sapply( table[,2:ncol(table)], as.numeric ) )

if( grepl("Total",colnames(table)[ncol(table)]) == TRUE){
  table <- table[,1:(ncol(table)-1)]
}

if(pivot_long==TRUE){
  table %<>% pivot_longer(!Country, names_to = "year", values_to = data_col_name)
  # non-year headers (e.g. obs table's Freq./Percent/Cum.) coerce to NA on purpose
  table %<>% mutate(year = suppressWarnings(as.integer(year)))
}

table %<>% filter(Country!="")

return(table)
}