
.PHONY: data models figures paper all

data:
	Rscript R/01_data_download.R
	Rscript R/02_preprocess_discretize.R

models:
	Rscript R/03_seriation_clustering.R
	Rscript R/04_markov_transitions.R
	Rscript R/05_glm_equity.R
	Rscript R/06_lp_policy.R
	Rscript R/08_response_surface.R

figures:
	Rscript R/07_figures.R

paper:
	@echo "Compile paper (knitr/quarto) here"

all: data models figures paper
