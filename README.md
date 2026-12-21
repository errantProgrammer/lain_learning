# 🛡️ lain_learning — Cybersecurity Notes, Labs & Writeups

Repositorio personal de estudio y práctica en **Ciberseguridad**, organizado en $\LaTeX$ modular con compilación granular y separación clara entre **apuntes teóricos**, **writeups/módulos prácticos** y **scripts/exploits ejecutables**.

---

## 📁 Estructura del Repositorio

```text
lain_learning/
├── main.tex              # Libro maestro (compila todo el repositorio)
├── Makefile              # Compilación modular (all, area, module, target, targets, watch)
├── style/
│   ├── cybersec.sty      # Núcleo visual, headers dinámicos, badges, dashboard y TOCs
│   └── csecboxes.sty     # API configurable de cajas y código (csecbox, cseccode, \csecInputCode)
├── templates/            # Plantillas base reutilizables
│   ├── note.tex          # Apunte teórico / tema individual
│   ├── module.tex        # Módulo agrupador (ej. computer101)
│   ├── writeup.tex       # Writeup de reto / máquina / sala
│   └── area.tex          # Índice maestro de un área o plataforma
├── notes/                # Apuntes teóricos organizados por dominio (redes, bash, etc.)
│   └── _index.tex
├── labs/                 # Plataformas, retos y writeups prácticos
│   ├── _index.tex
│   ├── pwn_college/      # Dojos y módulos (computer101, playing_with_programs)
│   ├── hackthebox/       # Máquinas resueltas (lame, ...)
│   └── ctf/              # Retos CTF (pico_format_string, ...)
└── build/                # Salida de PDFs generados (ignorado por Git)
```

> Los PDFs compilados no se versionan en Git (`*.pdf` y `build/` están en `.gitignore`). Se compilan y publican automáticamente mediante **GitHub Actions** en el Release `latest`:
> - [📘 Libro completo (`main.pdf`)](https://github.com/errantProgrammer/lain_learning/releases/download/latest/main.pdf)
> - [🧠 Apuntes teóricos (`notes.pdf`)](https://github.com/errantProgrammer/lain_learning/releases/download/latest/notes.pdf)
> - [🧪 Labs y writeups (`labs.pdf`)](https://github.com/errantProgrammer/lain_learning/releases/download/latest/labs.pdf)
> - [🎓 pwn.college (`pwn_college.pdf`)](https://github.com/errantProgrammer/lain_learning/releases/download/latest/pwn_college.pdf)
> - [🟩 Hack The Box (`hackthebox.pdf`)](https://github.com/errantProgrammer/lain_learning/releases/download/latest/hackthebox.pdf)
> - [🚩 CTF (`ctf.pdf`)](https://github.com/errantProgrammer/lain_learning/releases/download/latest/ctf.pdf)

---

## 🚀 Compilación Rápida (`Makefile`)

Requisitos: `pdflatex` (o `latexmk` para modo `watch`), `pygments` (para `minted`) y `-shell-escape` (ya incluido en el `Makefile`).

```bash
make help                                   # Ver todos los comandos
make list                                   # Listar áreas, módulos y targets detectados
make all                                    # Libro maestro -> build/main.pdf
make area NAME=pwn_college                  # Área completa -> build/labs/pwn_college/_area.pdf
make module NAME=computer101                # Módulo concreto -> build/labs/pwn_college/computer101/_module.pdf
make target NAME=lame                       # Writeup/tema único -> build/labs/hackthebox/lame/writeup.pdf
make targets LIST="lame pico_format_string" # Varios objetivos en una sola orden
make watch FILE=labs/hackthebox/lame/writeup.tex
make clean                                  # Limpia auxiliares temporales
make clean-all                              # Limpia auxiliares + build/
```

---

## 🧩 API de Estilo Configurable (`style/csecboxes.sty`)

### Cajas semánticas (`csecbox`)
```latex
\begin{csecbox}[type=note, title={Concepto clave}] ... \end{csecbox}
\begin{csecbox}[type=question, title={¿Por qué falla?}] ... \end{csecbox}
\begin{csecbox}[type=answer] ... \end{csecbox}
\begin{csecbox}[type=vuln, title={Samba RCE}, severity=Critical] ... \end{csecbox}
\begin{csecbox}[color=csecPurple, icon=\faTerminal, title={Personalizada}] ... \end{csecbox}
```
Tipos incluidos: `note`, `info`, `tip`, `warning`, `alert`, `question`, `answer`, `mitigation`, `learning`, `source`, `vuln`, `custom`.

### Código, terminal y flags (`cseccode` / `\csecInputCode`)
```latex
\begin{cseccode}[lang=bash, title={Escaneo inicial}]
nmap -sC -sV 10.10.10.3
\end{cseccode}

\begin{cseccode}[box=terminal, prompt={kali@lab:\~{}\#}]
id && whoami
\end{cseccode}

\begin{cseccode}[box=flag, title={User Flag}, status=CAPTURADA]
flag{ejemplo}
\end{cseccode}

% Incluir directamente un script real desde scripts/:
\csecInputCode[lang=python, lines, title={exploit.py}]{scripts/exploit.py}
```

---

## ➕ Cómo añadir contenido nuevo

1. **Nuevo apunte teórico:** copia `templates/note.tex` a `notes/<area>/<NN_tema>/topic.tex` (crea `assets/` y `scripts/` si aplica).
2. **Nuevo writeup/reto:** copia `templates/writeup.tex` a `labs/<plataforma>/<reto>/writeup.tex`.
3. **Nueva área/plataforma:** copia `templates/area.tex` a `notes/<area>/_area.tex` o `labs/<area>/_area.tex` y enlázala con `\subfile{...}` en `notes/_index.tex` o `labs/_index.tex`.
4. **Compila al instante** con `make target NAME=<reto>` o `make area NAME=<area>`.
