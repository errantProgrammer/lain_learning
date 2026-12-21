# ================================================================================
# lain_learning — Makefile de Compilación Modular (LaTeX + minted + subfiles)
# ================================================================================
ROOT_DIR   := $(CURDIR)
BUILD_DIR  := $(ROOT_DIR)/build
STYLE_DIR  := $(ROOT_DIR)/style

# Exportar ruta de paquetes (.sty) para cualquier nivel de subcarpeta
export TEXINPUTS := .:$(STYLE_DIR)//:$(TEXINPUTS)

PDFLATEX_BIN := pdflatex -synctex=1 -interaction=nonstopmode -shell-escape
TEXFOT       := $(shell command -v texfot 2>/dev/null)
PDFLATEX     := $(if $(TEXFOT),$(TEXFOT) $(PDFLATEX_BIN),$(PDFLATEX_BIN))
LATEXMK      := latexmk -pdf -pdflatex="$(PDFLATEX_BIN)"

# Descubrimiento automático de áreas, módulos y objetivos
AREAS   := $(sort $(wildcard notes/_index.tex labs/_index.tex notes/*/_area.tex labs/*/_area.tex))
MODULES := $(sort $(shell find notes labs -type f -name "_module.tex" 2>/dev/null))
TARGETS := $(sort $(shell find notes labs -type f \( -name "writeup.tex" -o -name "topic.tex" -o -name "note.tex" \) 2>/dev/null))

# Función reutilizable: $(call compile_tex,ruta/al/archivo.tex,pasadas)
define compile_tex
	@f="$(1)"; passes="$(2)"; \
	if [ ! -f "$$f" ]; then \
		echo "[!] No existe el archivo: $$f"; exit 1; \
	fi; \
	dir=$$(dirname "$$f"); \
	base=$$(basename "$$f"); \
	stem="$${base%.tex}"; \
	rel="$${f#./}"; \
	out_dir="$(BUILD_DIR)/$$(dirname "$$rel")"; \
	mkdir -p "$$out_dir"; \
	echo "[*] Compilando $$f ($$passes pasada(s))..."; \
	( \
		cd "$$dir" && mkdir -p _minted && \
		for i in $$(seq 1 $$passes); do \
			$(PDFLATEX) "$$base" || exit 1; \
		done \
	) || exit 1; \
	if [ -f "$$dir/$$stem.pdf" ]; then \
		mv -f "$$dir/$$stem.pdf" "$$out_dir/$$stem.pdf"; \
		echo "[+] PDF generado: $$out_dir/$$stem.pdf"; \
	fi
endef

.PHONY: all master area module target targets file watch list clean clean-all help

# ================================================================================
# 1. Compilar todo el proyecto (libro maestro)
# ================================================================================
all: master

master:
	$(call compile_tex,main.tex,2)

# ================================================================================
# 2. Compilar un área / categoría completa
#    Ej: make area NAME=notes | make area NAME=labs | make area NAME=pwn_college
# ================================================================================
area:
	@if [ -z "$(NAME)" ]; then \
		echo "[!] Especifica el área con NAME=<area> (ver: make list)"; \
		exit 1; \
	fi
	@match=""; \
	if [ "$(NAME)" = "notes" ] && [ -f "notes/_index.tex" ]; then match="notes/_index.tex"; \
	elif [ "$(NAME)" = "labs" ] && [ -f "labs/_index.tex" ]; then match="labs/_index.tex"; \
	elif [ -f "notes/$(NAME)/_area.tex" ]; then match="notes/$(NAME)/_area.tex"; \
	elif [ -f "labs/$(NAME)/_area.tex" ]; then match="labs/$(NAME)/_area.tex"; \
	fi; \
	if [ -z "$$match" ]; then \
		echo "[!] No se encontró área para: $(NAME)"; \
		echo "    Usa 'make list' para ver las áreas disponibles."; \
		exit 1; \
	fi; \
	$(MAKE) --no-print-directory file FILE="$$match"

# ================================================================================
# 3. Compilar un módulo / capítulo concreto
#    Ej: make module NAME=computer101
# ================================================================================
module:
	@if [ -z "$(NAME)" ]; then \
		echo "[!] Especifica el módulo con NAME=<modulo> (ver: make list)"; \
		exit 1; \
	fi
	@match=$$(find notes labs -type f -name "_module.tex" 2>/dev/null | grep -E "/$(NAME)/_module\.tex$$" | head -n 1); \
	if [ -z "$$match" ]; then \
		echo "[!] No se encontró módulo para: $(NAME)"; \
		echo "    Usa 'make list' para ver los módulos disponibles."; \
		exit 1; \
	fi; \
	$(MAKE) --no-print-directory file FILE="$$match"

# ================================================================================
# 4. Compilar un único tema, problema o writeup
#    Ej: make target NAME=lame | make target NAME=08endian_escapades
# ================================================================================
target:
	@if [ -z "$(NAME)" ]; then \
		echo "[!] Especifica el objetivo con NAME=<nombre> (ver: make list)"; \
		exit 1; \
	fi
	@match=$$(find notes labs -type f \( -name "writeup.tex" -o -name "topic.tex" -o -name "note.tex" \) 2>/dev/null | grep -E "/$(NAME)/(writeup|topic|note)\.tex$$" | head -n 1); \
	if [ -z "$$match" ]; then \
		match=$$(find notes labs -type f -name "*$(NAME)*.tex" 2>/dev/null | head -n 1); \
	fi; \
	if [ -z "$$match" ]; then \
		echo "[!] No se encontró objetivo para: $(NAME)"; \
		echo "    Usa 'make list' para ver los objetivos disponibles."; \
		exit 1; \
	fi; \
	$(MAKE) --no-print-directory file FILE="$$match"

# ================================================================================
# 5. Compilar un conjunto específico de objetivos (áreas, módulos o retos)
#    Ej: make targets LIST="lame pico_format_string computer101"
# ================================================================================
targets:
	@if [ -z "$(LIST)" ]; then \
		echo "[!] Especifica los objetivos con LIST=\"obj1 obj2 ...\""; \
		exit 1; \
	fi
	@for item in $(LIST); do \
		echo "------------------------------------------------------------"; \
		if [ "$$item" = "notes" ] || [ "$$item" = "labs" ] || [ -f "notes/$$item/_area.tex" ] || [ -f "labs/$$item/_area.tex" ]; then \
			$(MAKE) --no-print-directory area NAME="$$item" || exit 1; \
		elif [ -n "$$(find notes labs -type f -name '_module.tex' 2>/dev/null | grep -E "/$$item/_module\.tex$$")" ]; then \
			$(MAKE) --no-print-directory module NAME="$$item" || exit 1; \
		else \
			$(MAKE) --no-print-directory target NAME="$$item" || exit 1; \
		fi; \
	done
	@echo "[+] Todos los objetivos solicitados fueron compilados."

# ================================================================================
# 6. Compilar cualquier archivo por ruta exacta (2 pasadas)
#    Ej: make file FILE=labs/hackthebox/lame/writeup.tex
# ================================================================================
file:
	@if [ -z "$(FILE)" ]; then \
		echo "[!] Especifica el archivo con FILE=ruta/al/archivo.tex"; \
		exit 1; \
	fi
	$(call compile_tex,$(FILE),2)

# ================================================================================
# 7. Modo continuo en vivo (watch)
#    Ej: make watch | make watch FILE=labs/hackthebox/lame/writeup.tex
# ================================================================================
watch:
	@f="$(if $(FILE),$(FILE),main.tex)"; \
	if [ ! -f "$$f" ]; then \
		echo "[!] No existe el archivo: $$f"; exit 1; \
	fi; \
	dir=$$(dirname "$$f"); \
	base=$$(basename "$$f"); \
	echo "[*] Modo watch activado para: $$f"; \
	cd "$$dir" && mkdir -p _minted && $(LATEXMK) -pvc "$$base"

# ================================================================================
# 8. Utilidades: listar objetivos y limpiar artefactos
# ================================================================================
list:
	@echo "=== Áreas disponibles ==="
	@for f in $(AREAS); do echo "  - $$f"; done
	@echo "=== Módulos disponibles ==="
	@for f in $(MODULES); do echo "  - $$f"; done
	@echo "=== Targets disponibles (writeup / topic / note) ==="
	@for f in $(TARGETS); do echo "  - $$f"; done

clean:
	@echo "[*] Limpiando archivos temporales LaTeX..."
	@find . -type f \( -name "*.aux" -o -name "*.log" -o -name "*.toc" -o -name "*.synctex.gz" \
		-o -name "*.out" -o -name "*.targets" -o -name "*.listing" -o -name "*.fls" \
		-o -name "*.fdb_latexmk" -o -name "*.minted" \) -delete 2>/dev/null || true
	@find . -type d -name "_minted*" -exec rm -rf {} + 2>/dev/null || true
	@echo "[+] Limpieza completada."

clean-all: clean
	@echo "[*] Eliminando carpeta build/..."
	@rm -rf "$(BUILD_DIR)"
	@echo "[+] Limpieza total completada."

help:
	@echo "========================================================================="
	@echo "  lain_learning — Compilación Modular de Apuntes, Módulos y Writeups"
	@echo "========================================================================="
	@echo "  make (o make all)             Compila todo el libro (build/main.pdf)"
	@echo "  make area NAME=<area>         Compila un área (notes, labs, pwn_college, ...)"
	@echo "  make module NAME=<modulo>     Compila un módulo (computer101, ...)"
	@echo "  make target NAME=<reto|tema>  Compila un único tema/writeup"
	@echo "  make targets LIST=\"a b c\"     Compila varios objetivos en una sola orden"
	@echo "  make file FILE=<ruta.tex>     Compila un archivo exacto (2 pasadas)"
	@echo "  make watch [FILE=<ruta.tex>]  Compilación continua con latexmk"
	@echo "  make list                     Lista áreas, módulos y targets detectados"
	@echo "  make clean                    Elimina archivos auxiliares"
	@echo "  make clean-all                Elimina auxiliares y build/"
	@echo "========================================================================="
