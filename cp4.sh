#!/bin/bash
# ==========================================
# Autor: Instructor Sysadmin / Antigravity IDE
# Fecha: 2026-06-15
# Tema: Guía Docente - Colores en Terminal y Modularización (source)
# Versión: 5.0
# Uso: Copiar y pegar cada bloque en la terminal. Usar las preguntas
#      predefinidas ANTES de ejecutar el código para fomentar la deducción.
# ==========================================

# ---------------------------------------------------------
# DEMO 1: MAGIA VISUAL CON CÓDIGOS DE ESCAPE ANSI
# ---------------------------------------------------------

# OBJETIVO: Imprimir texto coloreado en la terminal utilizando secuencias de escape ANSI y el parámetro '-e' de echo.
# ESPERADO: La palabra "ERROR" aparecerá en rojo brillante, y luego el texto volverá a la normalidad.
# PREGUNTA: "Si nuestro script imprime 100 líneas de texto blanco y una de ellas es un error fatal, el usuario no lo notará. ¿Cómo 'hackeamos' la terminal para que pinte el texto sin tener que instalar programas externos?"
echo -e "Iniciando proceso..."
echo -e "\033[31m[ERROR CRÍTICO] Archivo no encontrado.\033[0m"
echo "El texto vuelve a la normalidad."


# ---------------------------------------------------------
# DEMO 2: ABSTRACCIÓN MEDIANTE VARIABLES Y LLAVES ${}
# ---------------------------------------------------------

# OBJETIVO: Guardar los códigos ANSI en variables para tener código limpio y legible.
# ESPERADO: Imprime mensajes en verde y azul sin necesidad de escribir la secuencia numérica compleja cada vez.
# TIP DOCENTE: Resalte por qué usamos llaves `${RED}` en lugar de `$RED`. Si pegamos texto justo después de la variable (ej. `$REDAlerta`), Bash buscaría una variable llamada 'REDAlerta' y fallaría.
# PREGUNTA: "Escribir '\\033[31m' en cada línea es una pesadilla de leer y fácil de escribir mal. ¿Cómo aplicamos buenas prácticas de programación para resolver esto?"
RED='\033[31m'
GREEN='\033[32m'
BLUE='\033[34m'
RESET='\033[0m'

echo -e "${GREEN}[OK]${RESET} Conexión a base de datos exitosa."
echo -e "${BLUE}[INFO]${RESET} Sincronizando directorios..."


# ---------------------------------------------------------
# DEMO 3: MODULARIZACIÓN Y EL COMANDO 'SOURCE'
# ---------------------------------------------------------

# OBJETIVO: Crear un archivo externo con las variables de color y cargarlo en la sesión actual usando 'source'.
# ESPERADO: Se creará un archivo 'theme.env'. Al borrar las variables actuales de la memoria y luego hacer 'source', los colores volverán a funcionar mágicamente.
# PREGUNTA: "Imaginemos que tenemos 50 scripts en nuestra empresa y todos usan estas variables de color. Si un día el jefe dice 'quiero que el rojo sea amarillo', tendríamos que editar 50 archivos a mano. ¿Cómo centralizamos esto al estilo Sysadmin?"

# Paso A: Creamos el archivo externo de configuración ("snippet" de variables)
echo -e "RED='\033[31m'\nGREEN='\033[32m'\nRESET='\033[0m'" > theme.env

# Paso B: Destruimos nuestras variables locales para simular un script nuevo
unset RED GREEN BLUE RESET

# Paso C: Demostramos que el color ya no funciona
echo -e "${GREEN}Este texto ya no es verde.${RESET}"

# Paso D: La magia de 'source' (carga el contenido del archivo en la memoria actual)
source theme.env
echo -e "${GREEN}¡Los colores han vuelto desde el archivo externo!${RESET}"