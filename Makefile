# Makefile para compilar as normas da UFCIRJ com Quarto.
#
# Estrutura esperada (cada norma em um subdiretorio com o mesmo nome do .qmd):
#   Makefile
#   2026-NORMA-DE-USO-CORREIO-ELETRONICO/2026-NORMA-DE-USO-CORREIO-ELETRONICO.qmd
#   ...
# Saidas (no mesmo nivel do Makefile): PDF/ e HTML/
#
# Alvos: all (padrao), pdf, html, extensions, list, clean, distclean

QUARTO    ?= quarto
EXTENSION ?= diegomcarvalho/ufci-rj-lex
PDF_DIR   := PDF
HTML_DIR  := HTML
MD_DIR    := MD
STAMP     := .ufci-rj-lex.installed

# Subdiretorios que contem DIR/DIR.qmd
DIRS   := $(patsubst %/,%,$(wildcard */))
NORMAS := $(foreach d,$(DIRS),$(if $(wildcard $(d)/$(d).qmd),$(d)))

PDFS  := $(addprefix $(PDF_DIR)/,$(addsuffix .pdf,$(NORMAS)))
HTMLS := $(addprefix $(HTML_DIR)/,$(addsuffix .html,$(NORMAS)))
MDS := $(addprefix $(MD_DIR)/,$(addsuffix .md,$(NORMAS)))


$(if $(NORMAS),,$(warning Nenhuma norma encontrada (esperado: SUBDIR/SUBDIR.qmd)))

.PHONY: all pdf md html extensions list clean distclean
.SECONDARY:
.NOTPARALLEL:

all: pdf html

pdf: $(PDFS)

html: $(HTMLS)

md: $(MDS)

extensions: $(addsuffix /$(STAMP),$(NORMAS))

list:
	@printf '%s\n' $(NORMAS)

$(PDF_DIR) $(HTML_DIR) $(MD_DIR):
	mkdir -p $@

# Instala a extensao ufci-rj-lex no subdiretorio da norma
%/$(STAMP):
	@command -v $(QUARTO) >/dev/null 2>&1 || { echo "Erro: '$(QUARTO)' nao encontrado no PATH" >&2; exit 1; }
	cd $* && $(QUARTO) add $(EXTENSION) --no-prompt
	@touch $@

# Regras por norma: compila no subdiretorio e copia o resultado para PDF/ e HTML/
define NORMA_RULES
$(PDF_DIR)/$(1).pdf: $(1)/$(1).qmd $(1)/$(STAMP) | $(PDF_DIR)
	cd $(1) && $(QUARTO) render $(1).qmd --to=clx-pdf
	cp -f $(1)/$(1).pdf $$@

$(HTML_DIR)/$(1).html: $(1)/$(1).qmd $(1)/$(STAMP) | $(HTML_DIR)
	cd $(1) && $(QUARTO) render $(1).qmd --to=clx-html
	cp -f $(1)/$(1).html $$@
	@if [ -d "$(1)/$(1)_files" ]; then rm -rf "$(HTML_DIR)/$(1)_files"; cp -R "$(1)/$(1)_files" "$(HTML_DIR)/$(1)_files"; fi

$(MD_DIR)/$(1).md: $(1)/$(1).qmd $(1)/$(STAMP) | $(MD_DIR)
	cd $(1) && $(QUARTO) render $(1).qmd --to=clx-gfm
	cp -f $(1)/$(1).md $$@
endef

$(foreach n,$(NORMAS),$(eval $(call NORMA_RULES,$(n))))

# Remove as saidas geradas (mantem a extensao instalada)
clean:
	rm -rf $(PDF_DIR) $(HTML_DIR) $(MD_DIR)
	@for n in $(NORMAS); do rm -rf "$$n/$$n.pdf" "$$n/brasao.pdf" "$$n/brasao-versao-oficial.jpg" "$$n/cefet-lex.cls" "$$n/_extensions" "$$n/.ufci-rj-lex.installed" "$$n/$$n.html" "$$n/$${n}_files"; done

# Remove tudo, inclusive as extensoes instaladas
distclean: clean
	@for n in $(NORMAS); do rm -rf "$$n/_extensions" "$$n/$(STAMP)"; done
