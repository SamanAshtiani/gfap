# Save a copy as config.local.R in the same project folder.
# Edit only the two source paths below. Keep the quotes around each path.
# Use forward slashes on Windows, for example C:/Users/Saman/private/file.sav.
# config.local.R is ignored by Git because it contains local storage paths.

swedish_file <- "~/REPLACE_WITH_PRIVATE_FOLDER/Results2026_FinalSIMOAplasma_noPnr.sav"
ppmi_file <- "~/REPLACE_WITH_PRIVATE_FOLDER/GFAP_MCI_PPMI_Dx.sav"

# The inventory creates a fresh folder here for each run. This parent folder
# must already exist, be writable, and be outside the code repository.
# Change it only if the Swedish input folder is not a suitable output location.
output_parent <- dirname(swedish_file)
