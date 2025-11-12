require(dplyr)
require(readr)
require(purrr)

get_data <- function(source_data_file) {

    # read the data
    data_source <- readRDS(source_data_file)

    # get study and subject ids
    id_df_olditems <- tibble(
        study_id = data_source$data_list$study_id_olditems, 
        sub_id = data_source$data_list$sub_id_olditems
    )
    id_df_newitems <- tibble(
        study_id = data_source$data_list$study_id_newitems, 
        sub_id = data_source$data_list$sub_id_newitems
    )

    # keep only unique rows
    id_df_unique <- id_df_olditems %>%
        distinct()

    # now create new object
    data_target <- list()
    for (i in 2:4){

        tmp_ids <- filter(id_df_unique, study_id == i)
        indx_olditems <- which(id_df_olditems$sub_id %in% tmp_ids$sub_id)
        indx_newitems <- which(id_df_newitems$sub_id %in% tmp_ids$sub_id)
    
        
        data_target[[i]] <- list()
        data_target[[i]][['K1']] <- data_source[['data_list']][['K1']]
        data_target[[i]][['K2']] <- data_source[['data_list']][['K2']]
        data_target[[i]][['K3']] <- data_source[['data_list']][['K3']]
        data_target[[i]][['M']] <- data_source[['data_list']][['M']]
        data_target[[i]][['St_olditems']] <- data_source[['data_list']][['St_olditems']]
        data_target[[i]][['St_newitems']] <- data_source[['data_list']][['St_newitems']]
        data_target[[i]][['X_design_olditems']] <- 
            data_source[['data_list']][['X_design_olditems']][indx_olditems,]
        data_target[[i]][['X_design_newitems']] <- 
            data_source[['data_list']][['X_design_newitems']][indx_newitems,]
        data_target[[i]][['W_design_olditems']] <- 
            data_source[['data_list']][['W_design_olditems']][indx_olditems,]
        data_target[[i]][['W_design_newitems']] <- 
            data_source[['data_list']][['W_design_newitems']][indx_newitems,]
        data_target[[i]][['C_design_olditems']] <- 
            data_source[['data_list']][['C_design_olditems']][indx_olditems,, drop=FALSE]
        data_target[[i]][['C_design_newitems']] <- 
            data_source[['data_list']][['C_design_newitems']][indx_newitems,, drop=FALSE]
        data_target[[i]][['sub_id_olditems']] <- 
            data_source[['data_list']][['sub_id_olditems']][indx_olditems]
        data_target[[i]][['sub_id_olditems']] <- match(
            data_target[[i]][['sub_id_olditems']], 
            unique(data_target[[i]][['sub_id_olditems']])
        )
        data_target[[i]][['sub_id_newitems']] <- 
            data_source[['data_list']][['sub_id_newitems']][indx_newitems]
        data_target[[i]][['sub_id_newitems']] <- match(
            data_target[[i]][['sub_id_newitems']], 
            unique(data_target[[i]][['sub_id_newitems']])
        )
        data_target[[i]][['study_id_olditems']] <- 
            data_source[['data_list']][['study_id_olditems']][indx_olditems]
        data_target[[i]][['study_id_newitems']] <- 
            data_source[['data_list']][['study_id_newitems']][indx_newitems]
        data_target[[i]][['cond_id_olditems']] <- 
            data_source[['data_list']][['cond_id_olditems']][indx_olditems]
        data_target[[i]][['cond_id_newitems']] <- 
            data_source[['data_list']][['cond_id_newitems']][indx_newitems]
        data_target[[i]][['y_count_olditems']] <- 
            data_source[['data_list']][['y_count_olditems']][indx_olditems]
        data_target[[i]][['y_count_newitems']] <- 
            data_source[['data_list']][['y_count_newitems']][indx_newitems]
        data_target[[i]][['n_count_olditems']] <- 
            data_source[['data_list']][['n_count_olditems']][indx_olditems]
        data_target[[i]][['n_count_newitems']] <- 
            data_source[['data_list']][['n_count_newitems']][indx_newitems]
        data_target[[i]][['N_olditems']] <- length(indx_olditems)
        data_target[[i]][['N_newitems']] <- length(indx_newitems)
        data_target[[i]][['S_olditems']] <- length(
            unique(data_target[[i]][['sub_id_olditems']])
        )
        data_target[[i]][['S_newitems']] <- length(
            unique(data_target[[i]][['sub_id_newitems']])
        )

    }


    return(list(
        dat = data_target,
        id_df_unique = id_df_unique
    ))
}
