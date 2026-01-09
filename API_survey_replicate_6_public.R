#!/usr/bin/env Rscript
token <- #token removed for privacy
url <- #url removed for privacy
formData <- list("token"=token,
                 content='record',
                 action='export',
                 format='json',
                 type='flat',
                 csvDelimiter='',
                 rawOrLabel='raw',
                 rawOrLabelHeaders='raw',
                 exportCheckboxLabel='false',
                 exportSurveyFields='false',
                 exportDataAccessGroups='false',
                 returnFormat='json'
)
response <- httr::POST(url, body = formData, encode = "form")
result <- httr::content(response)

# print(length(result))
record_id_list <- vector("list", length(result))
# publication_name_list <- vector("list", length(result))
# pub_date_list <- vector("list", length(result))
new_value <- 35
result_new <- result
result_new_old <- result
for (i in seq_along(result)) {
  if (nzchar(result[[i]][["publication_name"]]) == FALSE) {
    print("event occured")
    result[[i]][["publication_name"]] <- result[[i-1]][["publication_name"]]
    result[[i]][["pub_date"]] <- result[[i-1]][["pub_date"]]
  } else {
    print("else occured")
  
  }
  record_id_list[i] <- result[[i]][["record_id"]]
  # publication_name_list[i] <- result[[i]][["publication_name"]]
  # pub_date_list[i] <- result[[i]][["pub_date"]]
  result_new[[i]] <- c(result[[i]], figure_count = 0)
  
}

record_id_list_first <- record_id_list[1]
print(record_id_list_first)
# count = 0
######################################################

#count <- 0
# record_id_list_first <- result_new[[1]][["record_id"]]

record_id_count_list <- list()
count_list <- list()

for (i in seq_along(result_new)) {
  if (record_id_list_first == result_new[[i]][["record_id"]]) {
    #count <- count + 1
  } else {
    #count <- count -1
    count <- result_new[[i-1]][["redcap_repeat_instance"]]
    print(paste("Record ID:", record_id_list_first, "Count:", count))
    record_id_count_list <- append(record_id_count_list, record_id_list_first)
    count_list <- append(count_list, count)
    record_id_list_first <- result_new[[i]][["record_id"]]
    
    #count <- 0
  }
}
count <- result_new[[i]][["redcap_repeat_instance"]]
record_id_count_list <- append(record_id_count_list, record_id_list_first)
count_list <- append(count_list, count)


for (j in seq_along(record_id_count_list)) {
  for (i in seq_along(result_new)) {
    if (result_new[[i]][["record_id"]] == record_id_count_list[j]) {
      result_new[[i]][["figure_count"]] <- count_list[[j]]
    }
  }
}

if (is.list(result_new)) {
  result_new_df <- do.call(rbind, lapply(result_new, data.frame, stringsAsFactors=FALSE))
}




current_directory <- getwd()
print(current_directory)
#setwd("") working directory removed for privacy


# Write to csv
selected_columns <- result_new_df[, c("publication_name","figure_name", "pub_date", "main_contact", "data_deposited","figure_repository", "figure_count")]

#####################################################################################################


selected_columns$data_deposited <- as.character(selected_columns$data_deposited)
selected_columns$data_deposited[selected_columns$data_deposited == "1"] <- "yes"
selected_columns$data_deposited[selected_columns$data_deposited == "0"] <- "no"
selected_columns$figure_repository[selected_columns$figure_repository == "1"] <- "dbGap"
selected_columns$figure_repository[selected_columns$figure_repository == "2"] <- "Dryad"
selected_columns$figure_repository[selected_columns$figure_repository == "3"] <- "EMDB"
selected_columns$figure_repository[selected_columns$figure_repository == "4"] <- "EMPIAR"
selected_columns$figure_repository[selected_columns$figure_repository == "5"] <- "Figshare"
selected_columns$figure_repository[selected_columns$figure_repository == "6"] <- "GenBank"
selected_columns$figure_repository[selected_columns$figure_repository == "7"] <- "GitHub"
selected_columns$figure_repository[selected_columns$figure_repository == "8"] <- "IDR"
selected_columns$figure_repository[selected_columns$figure_repository == "9"] <- "ImmPort"
selected_columns$figure_repository[selected_columns$figure_repository == "10"] <- "INSDC"
selected_columns$figure_repository[selected_columns$figure_repository == "11"] <- "MassIVE"
selected_columns$figure_repository[selected_columns$figure_repository == "12"] <- "NCBI BioProject"
selected_columns$figure_repository[selected_columns$figure_repository == "13"] <- "NCBI GEO"
selected_columns$figure_repository[selected_columns$figure_repository == "14"] <- "NCBI SRA"
selected_columns$figure_repository[selected_columns$figure_repository == "15"] <- "NIH Preprint PubChem"
selected_columns$figure_repository[selected_columns$figure_repository == "16"] <- "ORCS"
selected_columns$figure_repository[selected_columns$figure_repository == "17"] <- "PDB"
selected_columns$figure_repository[selected_columns$figure_repository == "18"] <- "PRIDE"
selected_columns$figure_repository[selected_columns$figure_repository == "19"] <- "Protocols.io"
selected_columns$figure_repository[selected_columns$figure_repository == "20"] <- "Zenodo"
selected_columns$figure_repository[selected_columns$figure_repository == "21"] <- "Other"
#####################################################################################################



write.csv(selected_columns, file = "result_new_selected_columns.csv", row.names = FALSE)


# Confirmation message

print("result_new has been successfully exported to result_new.csv")



