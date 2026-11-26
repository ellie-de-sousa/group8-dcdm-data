Cleaning and quality control of mouse phenotyping data

    Files were obtained from the ‘group8_data/’  folder which stores the raw data in individual CSV files. Each file consists of 2 columns (field name and value).  
    
    ‘cleaning_script’ combines these files into a data frame with one line per an analysis. The values are then cleaned and standardised against the SOP. 
            -	Corrects malformed files and saves as ‘*_fixed.csv’
            -	Combines all correct files
            -	Corrects misspelled column names
            -	Cleans each column, removing stray characters and standardising format
            -	Fills missing gene symbols
            -	Removes duplicates
    
    ‘cleaned_data.csv’ is the final cleaned dataset consisting  of 27,313 rows and 21 columns
    
    ‘final_qc_scipt’ can then be run to ensure every analysis entry meets the requirements of the SOP before data is incorporated into the SQL database. 
